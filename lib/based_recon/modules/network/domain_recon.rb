# frozen_string_literal: true

require_relative "../../../ui_format"
require "resolv"
require "open-uri"
require "json"
require "cgi"

class DomainRecon
  include UiFormat

  HOST_RE = /\A(?:[a-z0-9](?:[a-z0-9-]{0,61}[a-z0-9])?\.)+[a-z]{2,63}\z/
  USER_AGENT = "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 " \
               "(KHTML, like Gecko) Chrome/129.0.0.0 Safari/537.36"

  SOURCES = {
    "crt.sh"       => :fetch_crtsh,
    "hackertarget" => :fetch_hackertarget
  }.freeze

  def initialize(target)
    @domain = normalize(target)
  end

  def run
    unless @domain
      puts "\n\e[31m[-]\e[0m #{critical_badge('INVALID DOMAIN')} Use a hostname like company.com"
      return
    end

    puts "\n#{GREEN}[*]#{RESET} Starting Domain Recon for: \e[1m#{@domain}#{RESET}"
    puts hint("Enumerates core DNS records and passive subdomains before pivoting into web/network modules.")
    check_dns
    subdomains = check_subdomains
    prompt_domain_pivots(@domain, subdomains)
  end

  private

  def normalize(target)
    raw  = target.to_s.strip.downcase.sub(%r{\A[a-z][a-z0-9+.\-]*://}, "")
    host = raw.split(%r{[/?#\\]}).first.to_s.sub(/\A.*@/, "").sub(/:\d+\z/, "").chomp(".")
    host.match?(HOST_RE) ? host : nil
  end

  def term_safe(text)
    text.to_s.gsub(/[[:cntrl:]&&[^\t]]/, "").strip
  end

  def check_dns
    puts "\n\e[4;37m[1/2] - DNS RECORDS\e[0m"
    puts hint("Network baseline: shows where the host resolves along with mail and security policies.")

    Resolv::DNS.open(nameserver: %w[1.1.1.1 8.8.8.8]) do |dns|
      dns.timeouts = 5

      ips = dns.getresources(@domain, Resolv::DNS::Resource::IN::A).map { |r| r.address.to_s }
      if ips.any?
        puts "#{GREEN}[+]#{RESET} IPv4 (A)     : #{ips.join(', ')}"
        puts hint("Primary IPv4 addresses; multiple IPs often indicate a CDN, load balancer, or Anycast.")
      end

      ns = dns.getresources(@domain, Resolv::DNS::Resource::IN::NS).map { |r| r.name.to_s }
      if ns.any?
        puts "#{GREEN}[+]#{RESET} Name Servers : #{ns.join(', ')}"
        puts hint("Authoritative servers responsible for answering DNS queries for this domain.")
      end

      mx = dns.getresources(@domain, Resolv::DNS::Resource::IN::MX).sort_by(&:preference)
      if mx.any?
        if mx.all? { |r| r.exchange.to_s.empty? }
          puts "#{GREEN}[+]#{RESET} Mail (MX)    : Null MX (domain declares it does not accept mail)"
          puts hint("Explicitly signals that the domain does not receive email (common on web/brand-only domains).")
        else
          list = mx.map { |r| "#{r.exchange} (#{r.preference})" }
          puts "#{GREEN}[+]#{RESET} Mail (MX)    : #{list.join(', ')}"
          puts hint("Mail exchange servers; lower preference numbers indicate higher delivery priority.")
        end
      end

      begin
        dns.getresources(@domain, Resolv::DNS::Resource::IN::TXT).each do |record|
          txt = term_safe(record.strings.join)
          puts "#{GREEN}[+]#{RESET} TXT Record   : #{txt}"
          if txt.start_with?("v=spf1")
            puts hint("SPF policy: defines authorized senders; '-all' blocks unauthorized sender spoofing.")
          end
        end
      rescue StandardError => error
        puts "#{YELLOW}[!]#{RESET} TXT Record   : #{critical_badge('QUERY FAILED')} (#{error.class})"
      end
    end
  rescue StandardError => error
    puts "\e[31m[-]#{RESET} DNS Error: #{critical_badge(error.message)}"
  end

  def check_subdomains
    puts "\n\e[4;37m[2/2] - SUBDOMAINS\e[0m"
    puts hint("Subdomains gathered from passive sources (crt.sh and HackerTarget); useful secondary targets.")

    raw_hosts = []
    errors    = []

    SOURCES.each do |name, fetcher|
      begin
        raw_hosts.concat(send(fetcher))
      rescue StandardError => error
        errors << "#{name}: #{error.class}"
      end
    end

    subdomains = clean_hosts(raw_hosts)

    if subdomains.empty?
      if errors.size == SOURCES.size
        puts "\e[31m[-]#{RESET} #{critical_badge('ALL SOURCES FAILED')} (#{errors.join('; ')})"
        puts hint("Source failures do not prove the domain has zero subdomains.")
      elsif errors.any?
        puts "#{YELLOW}[!]#{RESET} No subdomains found, but some sources failed (#{errors.join('; ')})."
        puts hint("Partial result: one or more sources failed or rate-limited the request.")
      else
        puts "#{YELLOW}[!]#{RESET} No subdomains found (all sources responded)."
      end
    else
      subdomains.each { |subdomain| puts "#{GREEN}[+]#{RESET} #{subdomain}" }
      puts "#{DIM}[*] Partial result, failed sources: #{errors.join('; ')}#{RESET}" if errors.any?
    end

    subdomains
  end

  def clean_hosts(hosts)
    hosts.map { |host| host.to_s.strip.downcase.delete_prefix("*.") }
         .select { |host| host.end_with?(".#{@domain}") && host.match?(HOST_RE) }
         .uniq
         .sort
  end

  def fetch_crtsh
    url  = "https://crt.sh/?q=%25.#{CGI.escape(@domain)}&output=json"
    body = URI.open(url, "User-Agent" => USER_AGENT, open_timeout: 10, read_timeout: 25).read
    JSON.parse(body).flat_map { |entry| entry["name_value"].to_s.split("\n") }
  end

  def fetch_hackertarget
    url  = "https://api.hackertarget.com/hostsearch/?q=#{CGI.escape(@domain)}"
    body = URI.open(url, "User-Agent" => USER_AGENT, open_timeout: 10, read_timeout: 10).read
    raise "rate limit or API error" if body.start_with?("error", "API count")

    body.each_line.map { |line| line.split(",").first.to_s }
  end

  def prompt_domain_pivots(domain, subdomains = [])
    return unless interactive_input?

    targets = ([domain] + Array(subdomains)).map do |t|
      normalize(t)
    end.compact.uniq
    return if targets.empty?

    selected_target = select_pivot_target(targets)
    return if selected_target.nil? || selected_target.empty?

    pivots = [
      { label: "WebInspector", class_name: "WebInspector", target: selected_target },
      { label: "VulnSpider",   class_name: "VulnSpider",   target: "https://#{selected_target}" },
      { label: "ShodanHost",   class_name: "ShodanHost",   target: selected_target }
    ]

    puts "\n#{CYAN}[?]#{RESET} Pivot options available for \e[97m#{selected_target}#{RESET}:"
    puts hint("WebInspector = headers/WAF/CMS | VulnSpider = exposures/CORS/CVEs | ShodanHost = ports/services.")

    pivots.each do |p|
      print "#{YELLOW}[>]#{RESET} Pivot to #{p[:label]} (\e[97m#{p[:target]}#{RESET})? [y/N]: "
      $stdout.flush
      answer = $stdin.gets&.strip&.downcase
      next unless %w[y yes s sim].include?(answer)

      run_pivot_class(p[:class_name], p[:target])
    end
  end

  def select_pivot_target(targets)
    return targets.first if targets.size == 1

    puts "\n#{CYAN}[?]#{RESET} Discovered targets:"
    puts hint("Pick a number from the list or enter another valid host; press Enter for the primary domain.")
    targets.first(10).each_with_index do |t, idx|
      puts "  #{GREEN}#{idx + 1}#{RESET}) #{t}"
    end

    print "#{YELLOW}[>]#{RESET} Select target index or host [default: 1 (#{targets.first})]: "
    $stdout.flush
    choice = $stdin.gets&.strip
    return targets.first if choice.nil? || choice.empty?

    if choice.match?(/\A\d+\z/)
      idx = choice.to_i - 1
      return targets[idx] if idx >= 0 && idx < targets.size
    end

    normalize(choice) || choice
  end

  def run_pivot_class(class_name, target)
    unless Object.const_defined?(class_name)
      puts "#{YELLOW}[!]#{RESET} #{critical_badge("#{class_name} NOT LOADED")}"
      return
    end

    klass = Object.const_get(class_name)
    puts "\n#{GREEN}[*]#{RESET} Pivoting to #{class_name} for: \e[1m#{target}#{RESET}\n"
    klass.new(target).run
    pivot_divider
  rescue StandardError => error
    puts "\e[31m[-]#{RESET} #{critical_badge('PIVOT FAILED')} (#{class_name} -> #{target}): #{error.message}"
    pivot_divider
  end

  def interactive_input?
    return false if $stdin.nil? || $stdin.closed?
    return true if $stdin.tty?

    $stdin == STDIN && !$stdin.eof?
  rescue IOError
    return false
  end
end