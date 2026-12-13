# frozen_string_literal: true

require "open-uri"
require "uri"
require "json"
require "digest"

class Github
  DATA_DIR    = File.expand_path("../../../../data", __dir__)
  GITHUB_API  = "https://api.github.com"
  USER_AGENTS = [
    "Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/124.0.0.0 Safari/537.36",
    "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/154.0.0.0 Safari/537.36 Edg/154.0.0.0",
    "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/124.0 Safari/537.36",
    "Mozilla/5.0 (Linux; Android 10; K) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/151.0.0.0 Mobile Safari/537.36",
    "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/155.0.0.0 Safari/537.36 Edg/155.0.0.0",
    "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36",
    "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.5 Safari/605.1.15",
    "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/129.0.0.0 Safari/537.36",
    "Mozilla/5.0 (Linux; Android 10; K) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/155.0.0.0 Safari/537.36",
    "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/143.0.0.0 Safari/537.36",
    "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/104.0.0.0 Safari/537.36",
    "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/144.0.0.0 Safari/537.36"
  ].freeze

  def initialize(username)
    @username = username.to_s.delete_prefix("@").strip
    @ua       = USER_AGENTS.sample
  end

  def run
    return puts("\n\e[31m[-]\e[0m Invalid username.") if @username.empty?

    puts "\n\e[92m[*]\e[0m Gathering GitHub OSINT intelligence for: \e[1m#{@username}\e[0m\n"

    profile = fetch_json("#{GITHUB_API}/users/#{encoded_user}")
    return unless profile

    display_profile(profile)
    display_organizations
    display_repositories
    display_gists
    display_ssh_keys
    display_leaked_emails
  end

  private

  def encoded_user
    URI.encode_www_form_component(@username)
  end

  def base_headers(accept: "application/vnd.github+json")
    {
      "User-Agent" => @ua,
      "Accept"     => accept
    }
  end

  def fetch_json(url, accept: "application/vnd.github+json")
    raw = URI.open(url, **base_headers(accept: accept), read_timeout: 8).read
    JSON.parse(raw)
  rescue OpenURI::HTTPError => error
    status = error.io&.status&.first
    if status == "404"
      puts "\e[31m[-]\e[0m User '#{@username}' not found on GitHub."
    elsif status == "403"
      puts "\e[33m[!]\e[0m GitHub API rate limit reached. Try again later."
    else
      puts "\e[33m[!]\e[0m HTTP error (#{error.message}) while fetching #{url}"
    end
    return nil
  rescue StandardError => error
    puts "\e[31m[-]\e[0m Request failed: #{error.message}"
    return nil
  end

  def display_profile(data)
    puts "\n\e[4;37m[1/6] - PROFILE & IDENTITY\e[0m"
    puts "\e[92m[+]\e[0m Login / ID   : #{data['login']} (#{data['id']})"
    puts "\e[92m[+]\e[0m Name         : #{data['name'] || 'N/A'}"
    puts "\e[92m[+]\e[0m Bio          : #{data['bio'].to_s.gsub(/\s+/, ' ').then { |b| b.empty? ? 'N/A' : b }}"
    puts "\e[92m[+]\e[0m Company      : #{data['company'] || 'N/A'}"
    puts "\e[92m[+]\e[0m Location     : #{data['location'] || 'N/A'}"
    puts "\e[92m[+]\e[0m Public Email : #{data['email'] || 'Not public'}"
    puts "\e[92m[+]\e[0m Blog / URL   : #{data['blog'].to_s.empty? ? 'N/A' : data['blog']}"
    puts "\e[92m[+]\e[0m Followers    : #{data['followers']} | Following: #{data['following']} | Public Repos: #{data['public_repos']}"
    puts "\e[92m[+]\e[0m Created / Upd: #{data['created_at']} -> #{data['updated_at']}"
    puts "\e[96m[*]\e[0m Profile URL  : #{data['html_url']}"

    socials = fetch_json("#{GITHUB_API}/users/#{encoded_user}/social_accounts")
    if socials.is_a?(Array) && socials.any?
      puts "\e[92m[+]\e[0m Social Links :"
      socials.each { |s| puts "    \e[90m->\e[0m #{s['provider']}: #{s['url']}" }
    end
  end

  def display_organizations
    puts "\n\e[4;37m[2/6] - PUBLIC ORGANIZATIONS\e[0m"
    orgs = fetch_json("#{GITHUB_API}/users/#{encoded_user}/orgs")
    return unless orgs.is_a?(Array)

    if orgs.empty?
      puts "\e[90m[-]\e[0m No public organizations found."
      return
    end

    puts "\e[92m[+]\e[0m Found #{orgs.size} organization(s):"
    orgs.each do |org|
      desc = org["description"].to_s.strip
      puts "  \e[93m• #{org['login']}\e[0m#{desc.empty? ? '' : " — #{desc}"}"
      puts "    https://github.com/#{org['login']}"
    end
  end

  def display_repositories
    puts "\n\e[4;37m[3/6] - TOP PUBLIC REPOSITORIES\e[0m"
    repos = fetch_json("#{GITHUB_API}/users/#{encoded_user}/repos?per_page=100&sort=updated")
    return unless repos.is_a?(Array)

    if repos.empty?
      puts "\e[90m[-]\e[0m No public repositories found."
      return
    end

    langs = repos.map { |r| r["language"] }.compact.tally.sort_by { |_, v| -v }.first(5)
    puts "\e[92m[+]\e[0m Top Languages: #{langs.map { |k, v| "#{k} (#{v})" }.join(', ')}" unless langs.empty?

    repos.first(8).each do |repo|
      flag = repo["fork"] ? " [FORK]" : ""
      puts "  \e[93m• #{repo['full_name']}\e[0m#{flag} \e[90m(#{repo['language'] || 'N/A'} | ★#{repo['stargazers_count']})\e[0m"
      puts "    #{repo['html_url']}"
    end
  end

  def display_gists
    puts "\n\e[4;37m[4/6] - PUBLIC GISTS\e[0m"
    gists = fetch_json("#{GITHUB_API}/users/#{encoded_user}/gists?per_page=20")
    return unless gists.is_a?(Array)

    if gists.empty?
      puts "\e[90m[-]\e[0m No public gists found."
      return
    end

    gists.first(8).each do |gist|
      files = (gist["files"] || {}).keys.join(", ")
      desc  = gist["description"].to_s.strip
      label = desc.empty? ? "(no description)" : desc
      puts "  \e[93m• #{label}\e[0m \e[90m[#{files}]\e[0m"
      puts "    #{gist['html_url']}"
    end
  end

  def display_ssh_keys
    puts "\n\e[4;37m[5/6] - PUBLIC SSH KEYS\e[0m"
    keys_url = "https://github.com/#{encoded_user}.keys"
    raw = URI.open(keys_url, "User-Agent" => @ua, read_timeout: 8).read.strip

    if raw.empty?
      puts "\e[90m[-]\e[0m No public SSH keys exposed."
      return
    end

    keys = raw.lines.map(&:strip).reject(&:empty?)
    puts "\e[92m[+]\e[0m Found #{keys.size} public key(s) at #{keys_url}:"
    keys.first(5).each do |k|
      parts = k.split
      type  = parts[0] || "key"
      label = parts[2] || "(no comment/host)"
      puts "  \e[90m->\e[0m #{type} \e[96m#{label}\e[0m"
    end
  rescue StandardError
    puts "\e[90m[-]\e[0m Could not fetch SSH keys."
  end

  def display_leaked_emails
    puts "\n\e[4;37m[6/6] - COMMIT & EVENT EMAILS\e[0m"
    events = fetch_json("#{GITHUB_API}/users/#{encoded_user}/events/public?per_page=100")
    return unless events.is_a?(Array)

    found = {}
    events.each do |ev|
      next unless ev["type"] == "PushEvent"

      Array(ev.dig("payload", "commits")).each do |c|
        email = c.dig("author", "email").to_s.strip
        name  = c.dig("author", "name").to_s.strip
        next if email.empty? || email.end_with?("users.noreply.github.com")

        found[email] ||= name
      end
    end

    if found.empty?
      puts "\e[90m[-]\e[0m No non-noreply emails found in recent public events."
    else
      puts "\e[92m[+]\e[0m Extracted #{found.size} email(s):"
      found.each { |email, name| puts "  \e[91m[!]\e[0m #{email} \e[90m(#{name})\e[0m" }
      lookup_commit_authors(found)
      prompt_email_pivot(found)
    end
  end

  def lookup_commit_authors(emails)
    return if emails.nil? || emails.empty?

    puts "\n\e[4;37m[REVERSE COMMIT EMAIL LOOKUP]\e[0m"
    emails.each_key do |email|
      encoded_email = URI.encode_www_form_component(email)
      url = "#{GITHUB_API}/search/commits?q=author-email:#{encoded_email}&per_page=1"

      puts "\n  \e[36m[~] Pivoting email:\e[0m #{email}"
      data = fetch_json(url, accept: "application/vnd.github.cloak-preview+json")
      next unless data.is_a?(Hash)

      if data["total_count"].to_i > 0
        item = Array(data["items"]).first || {}
        author_name  = item.dig("commit", "author", "name") || "N/A"
        github_login = item.dig("author", "login")
        repo_name    = item.dig("repository", "full_name")

        puts "    \e[32m[+]\e[0m Real Name   : #{author_name}"
        puts "    \e[32m[+]\e[0m GitHub User : #{github_login ? "https://github.com/#{github_login}" : 'Unlinked'}"
        puts "    \e[32m[+]\e[0m Sample Repo : #{repo_name ? "https://github.com/#{repo_name}" : 'N/A'}"
        puts "    \e[32m[+]\e[0m Total Hits  : #{data['total_count']} commits found"
      else
        puts "    \e[33m[!]\e[0m No public GitHub commits associated with this email."
      end
    end
  end

  def prompt_email_pivot(emails)
    return if emails.nil? || emails.empty?
    return unless $stdin.tty?

    email_list = emails.keys
    puts "\n\e[96m[?]\e[0m Found #{email_list.size} email(s) in commits/events."

    email_list.each do |email|
      print "\e[93m[>]\e[0m Pivot to EmailFootprint for \e[97m#{email}\e[0m? [y/N]: "
      answer = $stdin.gets&.strip&.downcase
      next unless %w[y yes s sim].include?(answer)

      pivot_to_email_module(email)
    end
  end

  def pivot_to_email_module(email)
    unless defined?(EmailFootprint)
      puts "\e[33m[!]\e[0m EmailFootprint class is not loaded."
      return
    end

    puts "\n\e[92m[*]\e[0m Pivoting to EmailFootprint for: \e[1m#{email}\e[0m\n"
    EmailFootprint.new(email).run
  rescue StandardError => error
    puts "\e[31m[-]\e[0m Email pivot failed for #{email}: #{error.message}"
  end
end