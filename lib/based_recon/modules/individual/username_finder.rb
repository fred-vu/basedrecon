# frozen_string_literal: true

require "net/http"
require "uri"

class UsernameFinder
  SITES = [
    { name: "Instagram",      url: "https://www.instagram.com/%s",                  error_msg: nil },
    { name: "Facebook",       url: "https://www.facebook.com/%s",                   error_msg: "not found" },
    { name: "Twitter",        url: "https://www.twitter.com/%s",                    error_msg: "page doesn’t exist" },
    { name: "YouTube",        url: "https://www.youtube.com/%s",                    error_msg: "Not Found" },
    { name: "Blogger",        url: "https://%s.blogspot.com",                       error_msg: nil },
    { name: "Reddit",         url: "https://www.reddit.com/user/%s",                error_msg: nil },
    { name: "Wordpress",      url: "https://%s.wordpress.com",                      error_msg: "Do you want to register" },
    { name: "Pinterest",      url: "https://www.pinterest.com/%s",                  error_msg: "?show_error" },
    { name: "GitHub",         url: "https://github.com/%s",                         error_msg: nil },
    { name: "Tumblr",         url: "https://%s.tumblr.com",                         error_msg: nil },
    { name: "Flickr",         url: "https://www.flickr.com/people/%s",              error_msg: "Not Found" },
    { name: "Steam",          url: "https://steamcommunity.com/id/%s",              error_msg: "The specified profile could not be found" },
    { name: "Vimeo",          url: "https://vimeo.com/%s",                          error_msg: nil },
    { name: "SoundCloud",     url: "https://soundcloud.com/%s",                     error_msg: nil },
    { name: "Disqus",         url: "https://disqus.com/%s",                         error_msg: nil },
    { name: "Medium",         url: "https://medium.com/@%s",                        error_msg: nil },
    { name: "DeviantART",     url: "https://%s.deviantart.com",                     error_msg: nil },
    { name: "VK",             url: "https://vk.com/%s",                             error_msg: nil },
    { name: "About.me",       url: "https://about.me/%s",                           error_msg: nil },
    { name: "Imgur",          url: "https://imgur.com/user/%s",                     error_msg: nil },
    { name: "Flipboard",      url: "https://flipboard.com/@%s",                     error_msg: nil },
    { name: "SlideShare",     url: "https://slideshare.net/%s",                     error_msg: nil },
    { name: "Fotolog",        url: "https://fotolog.com/%s",                        error_msg: nil },
    { name: "Spotify",        url: "https://open.spotify.com/user/%s",              error_msg: nil },
    { name: "Scribd",         url: "https://www.scribd.com/%s",                     error_msg: "show_404" },
    { name: "Badoo",          url: "https://www.badoo.com/en/%s",                   error_msg: nil },
    { name: "Patreon",        url: "https://www.patreon.com/%s",                    error_msg: nil },
    { name: "BitBucket",      url: "https://bitbucket.org/%s",                      error_msg: nil },
    { name: "DailyMotion",    url: "https://www.dailymotion.com/%s",                error_msg: nil },
    { name: "Etsy",           url: "https://www.etsy.com/shop/%s",                  error_msg: nil },
    { name: "CashMe",         url: "https://cash.me/%s",                            error_msg: nil },
    { name: "Behance",        url: "https://www.behance.net/%s",                    error_msg: nil },
    { name: "GoodReads",      url: "https://www.goodreads.com/%s",                  error_msg: nil },
    { name: "Instructables",  url: "https://www.instructables.com/member/%s",       error_msg: nil },
    { name: "Keybase",        url: "https://keybase.io/%s",                         error_msg: nil },
    { name: "Kongregate",     url: "https://kongregate.com/accounts/%s",            error_msg: nil },
    { name: "LiveJournal",    url: "https://%s.livejournal.com",                    error_msg: nil },
    { name: "AngelList",      url: "https://angel.co/%s",                           error_msg: nil },
    { name: "last.fm",        url: "https://last.fm/user/%s",                       error_msg: nil },
    { name: "Dribbble",       url: "https://dribbble.com/%s",                       error_msg: nil },
    { name: "Codecademy",     url: "https://www.codecademy.com/%s",                 error_msg: nil },
    { name: "Gravatar",       url: "https://en.gravatar.com/%s",                    error_msg: nil },
    { name: "Pastebin",       url: "https://pastebin.com/u/%s",                     error_msg: "location: /index" },
    { name: "Foursquare",     url: "https://foursquare.com/%s",                     error_msg: nil },
    { name: "Roblox",         url: "https://www.roblox.com/user.aspx?username=%s",  error_msg: nil },
    { name: "Gumroad",        url: "https://www.gumroad.com/%s",                    error_msg: nil },
    { name: "Newgrounds",     url: "https://%s.newgrounds.com",                     error_msg: nil },
    { name: "Wattpad",        url: "https://www.wattpad.com/user/%s",               error_msg: nil },
    { name: "Canva",          url: "https://www.canva.com/%s",                      error_msg: nil },
    { name: "CreativeMarket", url: "https://creativemarket.com/%s",                 error_msg: "404eef72" },
    { name: "Trakt",          url: "https://www.trakt.tv/users/%s",                 error_msg: nil },
    { name: "500px",          url: "https://500px.com/%s",                          error_msg: nil },
    { name: "Buzzfeed",       url: "https://buzzfeed.com/%s",                       error_msg: nil },
    { name: "TripAdvisor",    url: "https://tripadvisor.com/members/%s",            error_msg: nil },
    { name: "HubPages",       url: "https://%s.hubpages.com",                       error_msg: nil },
    { name: "Contently",      url: "https://%s.contently.com",                      error_msg: nil },
    { name: "Houzz",          url: "https://houzz.com/user/%s",                     error_msg: "an error has occurred" },
    { name: "blip.fm",        url: "https://blip.fm/%s",                            error_msg: nil },
    { name: "Wikipedia",      url: "https://www.wikipedia.org/wiki/User:%s",        error_msg: nil },
    { name: "HackerNews",     url: "https://news.ycombinator.com/user?id=%s",       error_msg: "No such user" },
    { name: "CodeMentor",     url: "https://www.codementor.io/%s",                  error_msg: nil },
    { name: "ReverbNation",   url: "https://www.reverbnation.com/%s",               error_msg: nil },
    { name: "Designspiration",url: "https://www.designspiration.net/%s",            error_msg: nil },
    { name: "Bandcamp",       url: "https://www.bandcamp.com/%s",                   error_msg: nil },
    { name: "ColourLovers",   url: "https://www.colourlovers.com/love/%s",          error_msg: nil },
    { name: "IFTTT",          url: "https://www.ifttt.com/p/%s",                    error_msg: nil },
    { name: "Ebay",           url: "https://www.ebay.com/usr/%s",                   error_msg: "eBay Profile - error" },
    { name: "Slack",          url: "https://%s.slack.com",                          error_msg: nil },
    { name: "OkCupid",        url: "https://www.okcupid.com/profile/%s",            error_msg: nil },
    { name: "Trip",           url: "https://www.trip.skyscanner.com/user/%s",       error_msg: nil },
    { name: "Ello",           url: "https://ello.co/%s",                            error_msg: nil },
    { name: "Tracky",         url: "https://tracky.com/user/%s",                    error_msg: nil },
    { name: "Tripit",         url: "https://www.tripit.com/people/%s#/profile/basic-info", error_msg: "location: https://www.tripit.com/home" },
    { name: "Basecamp",       url: "https://%s.basecamphq.com/login",               error_msg: nil }
  ].freeze

  GENERIC_ERRORS = [
    /page not found/i,
    /user not found/i,
    /profile not found/i,
    /account suspended/i,
    /doesn't exist/i,
    /does not exist/i
  ].freeze

  USER_AGENT = [
    "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/124.0.0.0 Safari/537.36",
    "Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/124.0.0.0 Safari/537.36",
    "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/17.0 Safari/605.1.15",
    "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/104.0.0.0 Safari/537.36",
    "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/144.0.0.0 Safari/537.36"
  ].freeze

  MAX_CONCURRENCY = 16
  MAX_REDIRECTS   = 4

  def initialize(username)
    @username = username.to_s.strip.delete_prefix("@")
    @mutex    = Mutex.new
  end

  def run
    return [] if @username.empty?

    puts "\e[32m\n[*] Searching for '#{@username}' in #{SITES.size} sites...\e[0m\n\n"
    found_entries = []
    queue = Queue.new
    SITES.each { |site| queue << site }

    workers = Array.new([MAX_CONCURRENCY, SITES.size].min) do
      Thread.new do
        until queue.empty?
          site = begin
            queue.pop(true)
          rescue ThreadError
            return nil
          end
          next unless site

          check_site(site, found_entries)
        end
      end
    end

    workers.each(&:join)

    found_urls = found_entries.map { |entry| entry[:url] }
    puts "\n\e[32m[*] Search completed! Found #{found_urls.size} profiles.\e[0m"

    prompt_github_pivot(found_entries)
    found_urls
  end

  def prompt_github_pivot(found_entries)
    return if found_entries.nil? || found_entries.empty?
    return unless interactive_input?

    github_targets = found_entries.select do |entry|
      entry[:name].to_s.downcase == "github" ||
        entry[:url].to_s.match?(/\Ahttps?:\/\/(www\.)?github\.com\/[^\/?#]+\/?\z/i)
    end

    return if github_targets.empty?

    github_targets.each do |entry|
      candidate = extract_github_username(entry[:url]) || @username
      next if candidate.to_s.strip.empty?

      print "\e[93m[>]\e[0m GitHub profile detected (\e[97m#{entry[:url]}\e[0m). Pivot to Github module for \e[97m#{candidate}\e[0m? [y/N]: "
      $stdout.flush
      answer = $stdin.gets&.strip&.downcase
      next unless %w[y yes s sim].include?(answer)

      pivot_to_github_module(candidate)
    end
  end

  def extract_github_username(url)
    uri = URI.parse(url.to_s)
    path_parts = uri.path.to_s.split("/").reject(&:empty?)
    path_parts.first
  rescue URI::InvalidURIError
    return nil
  end

  def pivot_to_github_module(username)
    unless defined?(Github)
      puts "\e[33m[!]\e[0m Github class is not loaded."
      return
    end

    puts "\n\e[92m[*]\e[0m Pivoting to Github for: \e[1m#{username}\e[0m\n"
    Github.new(username).run
  rescue StandardError => error
    puts "\e[31m[-]\e[0m GitHub pivot failed for #{username}: #{error.message}"
  end

  private

  def interactive_input?
    return false if $stdin.nil? || $stdin.closed?
    return true if $stdin.tty?

    $stdin == STDIN && !$stdin.eof?
  rescue IOError
    false
  end

  def check_site(site, found_entries)
    initial_url = format(site[:url], URI.encode_www_form_component(@username))
    ua = USER_AGENT.sample

    response, final_url = fetch_with_redirects(initial_url, ua)
    return unless response&.is_a?(Net::HTTPSuccess)

    body = response.body.to_s
    return if body.bytesize < 400
    return if site[:error_msg] && body.include?(site[:error_msg])
    return if GENERIC_ERRORS.any? { |rx| body.match?(rx) }
    return unless body.downcase.include?(@username.downcase)

    @mutex.synchronize do
      puts "\e[32m[+]\e[0m #{site[:name].ljust(15)}: #{final_url}"
      found_entries << { name: site[:name], url: final_url }
    end
  rescue StandardError
    nil
  end

  def fetch_with_redirects(url_str, user_agent, limit = MAX_REDIRECTS)
    current_url = url_str
    redirects_left = limit

    loop do
      uri = URI.parse(current_url)
      return [nil, current_url] unless uri.is_a?(URI::HTTP) || uri.is_a?(URI::HTTPS)

      http = Net::HTTP.new(uri.host, uri.port)
      http.use_ssl = (uri.scheme == "https")
      http.open_timeout = 5
      http.read_timeout = 6

      request = Net::HTTP::Get.new(uri.request_uri)
      request["User-Agent"] = user_agent
      request["Accept"] = "text/html,application/xhtml+xml,application/xml;q=0.9,*/*;q=0.8"
      request["Accept-Language"] = "en-US,en;q=0.9"
      request["Connection"] = "close"

      res = http.request(request)

      if res.is_a?(Net::HTTPRedirection) && res["location"] && redirects_left > 0
        current_url = URI.join(current_url, res["location"]).to_s
        redirects_left -= 1
        next
      end

      return [res, current_url]
    end
  rescue StandardError
    return [nil, current_url]
  end
end