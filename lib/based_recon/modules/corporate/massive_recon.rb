# frozen_string_literal: true

require "resolv"
require "open-uri"
require "json"
require "tty-prompt"
require "cgi"
require "erb"
require "base64"
require "stringio"
require "socket"
require "fileutils"
require "puma"
require "puma/configuration"
require "puma/launcher"

class MassiveRecon
  LOGO_PATH     = File.expand_path("../../../../basedrecon_logo.png", __dir__)
  TEMPLATE_PATH = File.expand_path("../../../../data/report.html.erb", __dir__)
  NOISE_PATTERNS = [
    /crt\.sh:\s*OpenURI::HTTPError/i,
    /Tip:\s*Set a Shodan API Key/i
  ].freeze

  def initialize(target, port: 4444)
    @domain   = normalize_domain(target)
    @port     = port
    @prompt   = TTY::Prompt.new(active_color: :green, interrupt: :signal)
    @sections = {}
  end

  def run
    if @domain.empty?
      puts "\e[31m[-]\e[0m Invalid target domain."
      return
    end

    puts "\n\e[92m[*] Starting Massive Scan for: #{@domain}\e[0m"

    ip   = resolve_ip(@domain)
    cnpj = extract_cnpj

    puts "\e[90m    Resolved IP: #{ip || 'none'} | CNPJ (.br): #{cnpj || 'n/a'}\e[0m"

    capture("Domain & Subdomains") { DomainRecon.new(@domain).run }        if defined?(DomainRecon)
    capture("Web Inspector")       { WebInspector.new(@domain).run }       if defined?(WebInspector)
    capture("Corporate Identity")  { CorporateIdentity.new(@domain).run }  if defined?(CorporateIdentity)
    capture("CNPJ Corporate")      { CNPJRecon.new(cnpj).run }             if cnpj && defined?(CNPJRecon)
    capture("IP Geolocation")      { IPGeolocate.new(ip).run }             if ip && defined?(IPGeolocate)
    capture("Vuln & Exposure")     { VulnSpider.new(@domain).run }         if defined?(VulnSpider)
    capture("Shodan Host Recon")   { ShodanHost.new(ip).run }              if ip && defined?(ShodanHost)

    print_summary
    puts "\n\e[92m[+] Scan complete!\e[0m"

    if @prompt.yes?("\n\e[4;93m[LOCAL SERVER]\e[0m Start local BasedRecon server with HTML report?", default: true)
      start_puma
    end
  end

  private

  def normalize_domain(raw)
    raw.to_s.strip.downcase
       .sub(%r{\Ahttps?://}, "")
       .sub(/\Awww\./, "")
       .split("/")
       .first
       .to_s
  end

  def resolve_ip(domain)
    Resolv.getaddress(domain)
  rescue Resolv::ResolvError, StandardError
    return nil
  end

  def capture(title, &block)
    return unless block

    buffer = StringIO.new
    def buffer.write(str)
      STDOUT.write(str)
      super(str.to_s.b)
    end

    previous_stdout = $stdout
    $stdout = buffer

    begin
      block.call
    rescue StandardError => e
      puts "\n[-] Module error (#{title}): #{e.message}"
    ensure
      $stdout = previous_stdout
    end

    clean = sanitize_output(buffer.string)
    @sections[title] = clean unless clean.empty?
  end

  def sanitize_output(raw)
    text = raw.to_s.force_encoding("UTF-8").scrub.gsub(/\e\[[0-9;]*m/, "")
    lines = text.lines.reject { |line| NOISE_PATTERNS.any? { |pat| line.match?(pat) } }
    lines.join.strip
  end

  def print_summary
    puts "\n\e[4;37mSCAN SUMMARY\e[0m"
    if @sections.empty?
      puts "  \e[90mNo module output captured.\e[0m"
      return
    end

    @sections.each do |title, content|
      line_count = content.lines.size
      puts "  \e[92m[+]\e[0m #{title.ljust(22)} \e[90m(#{line_count} lines)\e[0m"
    end
  end

  def extract_cnpj
    return nil unless @domain.end_with?(".br")

    res = URI.open(
      "https://rdap.registro.br/domain/#{@domain}",
      "User-Agent" => "BasedRecon/1.0",
      read_timeout: 5,
      open_timeout: 5
    ).read
    doc = JSON.parse(res).dig("entities", 0, "handle").to_s.gsub(/\D/, "")
    doc.size == 14 ? doc : nil
  rescue StandardError
    return nil
  end

  def build_html
    logo_b64 = File.exist?(LOGO_PATH) ? Base64.strict_encode64(File.binread(LOGO_PATH)) : nil
    template = File.read(TEMPLATE_PATH, encoding: "UTF-8")
    ERB.new(template).result(binding)
  end

  def format_terminal_output(text)
    CGI.escapeHTML(text.to_s.dup.force_encoding("UTF-8").scrub)
       .gsub("[+]", "<span class='t-ok'>[+]</span>")
       .gsub("[!]", "<span class='t-warn'>[!]</span>")
       .gsub("[-]", "<span class='t-err'>[-]</span>")
       .gsub("[*]", "<span class='t-info'>[*]</span>")
       .gsub("-&gt;", "<span class='t-arrow'>-&gt;</span>")
       .gsub("→", "<span class='t-arrow'>→</span>")
  end

  def start_puma
    html = build_html
    FileUtils.mkdir_p("reports")
    report_path = File.join("reports", "#{@domain}.html")
    File.write(report_path, html)

    url = "http://127.0.0.1:#{@port}"
    app = ->(_env) { [200, { "content-type" => "text/html; charset=utf-8" }, [html]] }

    config = Puma::Configuration.new do |c|
      c.bind "tcp://127.0.0.1:#{@port}"
      c.app app
      c.quiet true
    end

    launcher = Puma::Launcher.new(config)
    puts "[\033[4;34mBASEDRECON SERVER\033[0m] Report saved at #{report_path} | Live at #{url} (Press CTRL+C to stop)\e[0m"
    open_browser(url)
    launcher.run
  rescue Interrupt
    launcher&.stop
    puts "\n\033[31m[!]\033[0m Server stopped and port #{@port} released.\e[0m"
  end

  def open_browser(url)
    if Gem.win_platform?
      system("cmd", "/c", "start", "", url)
    elsif File.executable?("/usr/bin/xdg-open") || system("command -v xdg-open > /dev/null 2>&1")
      system("xdg-open", url)
    end
  rescue StandardError
    return nil
  end
end