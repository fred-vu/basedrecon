# frozen_string_literal: true

require_relative "../../../ui_format"
require "net/http"
require "uri"
require "openssl"
require "json"

class VulnSpider
  include UiFormat

  SNIPER_PROBES = [
    { path: "/.env",                    name: "Environment File (.env)",       match: /DB_|APP_|SECRET|KEY|PASSWORD/i, severity: "CRITICAL" },
    { path: "/.git/HEAD",               name: "Exposed Git Repository",        match: /ref:\s+refs\/heads\//i,         severity: "CRITICAL" },
    { path: "/wp-config.php.bak",       name: "WordPress Config Backup",       match: /DB_NAME|DB_PASSWORD/i,          severity: "CRITICAL" },
    { path: "/docker-compose.yml",      name: "Docker Compose Config",         match: /version:|services:/i,           severity: "HIGH" },
    { path: "/phpinfo.php",             name: "PHP Info Disclosure",           match: /phpinfo\(\)|PHP Version/i,      severity: "HIGH" },
    { path: "/actuator/env",            name: "Spring Boot Actuator Env",      match: /propertySources|systemProperties/i, severity: "HIGH" },
    { path: "/wp-json/wp/v2/users",     name: "WP User Enumeration API",       match: /\["id":|"slug":/i,              severity: "MEDIUM" },
    { path: "/swagger.json",            name: "Swagger API Documentation",     match: /"swagger":|"openapi":/i,        severity: "MEDIUM" },
    { path: "/.well-known/security.txt",name: "Security Policy Disclosure",    match: /Contact:/i,                     severity: "INFO" },
    { path: "/server-status",           name: "Apache Server Status",          match: /Apache Server Status/i,         severity: "MEDIUM" },
    { path: "/backup.sql",              name: "Database Dump (backup.sql)",    match: /CREATE TABLE|INSERT INTO/i,     severity: "CRITICAL" }
  ].freeze

  def initialize(target)
    clean = target.to_s.strip.downcase.sub(%r{^https?://}, "").split("/").first
    @host = clean
    @base_url = "https://#{clean}"
  end

  def run
    puts "\n\e[4;34m[RAPID VULN MODE]\e[0m Launching targeted exposure & CVE checks on \e[1m#{@host}\e[0m..."
    puts hint("Runs quick HTTP fingerprinting, sensitive path checks, and CORS validation before infrastructure pivoting.")

    check_server_cves
    run_exposure_probes
    check_cors_misconfig
    prompt_shodan_pivot(@host)
  end

  private

  def check_server_cves
    puts "\n\e[4;37m[1/3] - SOFTWARE FINGERPRINT & CVE LOOKUP\e[0m"
    puts hint("Inspects response headers for server/framework versions and queries known CVEs.")

    res = http_get("/")
    return puts "\e[31m[-]#{RESET} #{critical_badge('HOST UNREACHABLE')} Target did not respond over HTTPS." unless res

    server = res["server"].to_s.strip
    powered = res["x-powered-by"].to_s.strip

    puts "#{GREEN}[+]#{RESET} Server Header   : #{server.empty? ? 'Hidden' : server}"
    puts "#{GREEN}[+]#{RESET} X-Powered-By    : #{powered.empty? ? 'Hidden' : powered}"

    [server, powered].each do |banner|
      next unless banner =~ %r{([a-zA-Z\-]+)/(\d+\.\d+(?:\.\d+)?)}

      product = Regexp.last_match(1).downcase
      version = Regexp.last_match(2)
      puts "#{YELLOW}[*]#{RESET} Detected Version: #{CYAN}#{product} #{version}#{RESET} -> Querying CVE database..."
      query_cves(product, version)
    end
  end

  def query_cves(product, version)
    uri = URI.parse("https://cve.circl.lu/api/search/#{product}/#{version}")
    res = Net::HTTP.get_response(uri)
    return unless res.code == "200"

    data = JSON.parse(res.body)
    results = data.is_a?(Hash) ? Array(data["results"]) : Array(data)

    if results.empty?
      puts "    #{GREEN}-> No direct CVEs listed in CIRCL feed for #{product} #{version}.#{RESET}"
    else
      results.first(5).each do |cve|
        id = cve["id"] || cve["cveMetadata"]&.dig("cveId")
        puts "    \e[31m[!]#{RESET} #{critical_badge(id)}" if id
      end
      puts hint("Verify whether the exposed version matches a vulnerable build or patch backport.")
    end
  rescue StandardError
    puts "    #{DIM}-> Passive CVE lookup skipped (timeout).#{RESET}"
  end

  def run_exposure_probes
    puts "\n\e[4;37m[2/3] - CRITICAL FILE & ENDPOINT EXPOSURE\e[0m"
    puts hint("Checks common config files, backups, debug endpoints, and security disclosures.")

    i = 0
    mutex = Mutex.new
    threads = SNIPER_PROBES.map do |probe|
      Thread.new do
        res = http_get(probe[:path])
        next unless res && res.code == "200" && res.body.to_s.match?(probe[:match])

        mutex.synchronize do
          i += 1
          if probe[:severity] == "CRITICAL"
            puts "\e[31m[!]#{RESET} #{critical_badge("[#{probe[:severity]}] #{probe[:name]}")} : #{@base_url}#{probe[:path]}"
          else
            color = probe[:severity] == "HIGH" ? "\e[91m" : YELLOW
            puts "#{color}[!] [#{probe[:severity]}] #{probe[:name].ljust(28)}:#{RESET} #{@base_url}#{probe[:path]}"
          end
        end
      end
    end

    threads.each(&:join)
    puts "#{GREEN}[+]#{RESET} Clean surface: No exposed .env, .git, or backup files found." if i.zero?
  end

  def check_cors_misconfig
    puts "\n\e[4;37m[3/3] - CORS MISCONFIGURATION CHECK\e[0m"
    puts hint("Tests how the target responds to a cross-origin request with an untrusted Origin header.")

    evil_origin = "https://evil-attacker.com"
    res = http_get("/", { "Origin" => evil_origin })
    return unless res

    action = res["access-control-allow-origin"]
    acac = res["access-control-allow-credentials"]

    if action == evil_origin && acac == "true"
      puts "\e[31m[!]#{RESET} #{critical_badge('CRITICAL CORS VULN')} Server reflects arbitrary Origin with Credentials=true!"
    elsif action == "*"
      puts "#{YELLOW}[!] PERMISSIVE CORS    :#{RESET} Access-Control-Allow-Origin is set to wildcard (*)"
      puts hint("Wildcard CORS allows any origin to read public responses; ensure no sensitive data or auth relies on it.")
    else
      puts "#{GREEN}[+]#{RESET} CORS Policy     : Secure (No arbitrary origin reflection)"
    end
  end

  def prompt_shodan_pivot(host)
    return unless interactive_input?
    return if host.to_s.strip.empty?

    puts "\n#{CYAN}[?]#{RESET} Next-step infrastructure pivot for \e[97m#{host}#{RESET}:"
    puts hint("Correlates web findings with open ports, banners, CPEs, and InternetDB CVEs (PaaS/CDN IPs may belong to the edge provider).")
    print "#{YELLOW}[>]#{RESET} Pivot to ShodanHost (\e[97m#{host}#{RESET})? [y/N]: "
    $stdout.flush

    answer = $stdin.gets&.strip&.downcase
    return unless %w[y yes s sim].include?(answer)

    unless Object.const_defined?("ShodanHost")
      puts "#{YELLOW}[!]#{RESET} #{critical_badge('SHODANHOST NOT LOADED')}"
      return
    end

    puts "\n#{GREEN}[*]#{RESET} Pivoting to ShodanHost for: \e[1m#{host}#{RESET}\n"
    ShodanHost.new(host).run
    pivot_divider
  rescue StandardError => error
    puts "\e[31m[-]#{RESET} #{critical_badge('PIVOT FAILED')} (ShodanHost -> #{host}): #{error.message}"
    pivot_divider
  end

  def interactive_input?
    return false if $stdin.nil? || $stdin.closed?
    return true if $stdin.tty?

    $stdin == STDIN && !$stdin.eof?
  rescue IOError
    return false
  end

  def http_get(path, extra_headers = {})
    uri = URI.parse("#{@base_url}#{path}")
    Net::HTTP.start(uri.host, uri.port, use_ssl: true, verify_mode: OpenSSL::SSL::VERIFY_NONE, open_timeout: 5, read_timeout: 5) do |http|
      headers = { "User-Agent" => "Mozilla/5.0 (Windows NT 10.0; Win64; x64) Chrome/129.0.0.0 Safari/537.36" }.merge(extra_headers)
      http.request(Net::HTTP::Get.new(uri.request_uri, headers))
    end
  rescue StandardError
    return nil
  end
end
