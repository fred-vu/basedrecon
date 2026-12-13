# frozen_string_literal: true

module UiFormat
  RED_BG = "\e[41;97m"
  RESET  = "\e[0m"
  DIM    = "\e[90m"
  CYAN   = "\e[96m"
  GREEN  = "\e[92m"
  YELLOW = "\e[93m"

  def critical_badge(text)
    "#{RED_BG} #{text} #{RESET}"
  end

  def hint(text)
    "#{DIM}    ↳ #{text}#{RESET}"
  end

  def pivot_divider
    puts "\n#{DIM}#{'─' * 62}#{RESET}"
  end
end
