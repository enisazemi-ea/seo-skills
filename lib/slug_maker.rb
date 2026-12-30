# frozen_string_literal: true

# Makes short, readable web addresses from page titles.
#
# A good address has only small letters, digits and hyphens, keeps the words
# that people search for and drops the small words in between. German umlauts
# are written out ("ü" becomes "ue"), because that is how people read them.
#
# The module changes text only. It does not read or change a website. When a
# page is already online, keep its address: a new one needs a redirect.
#
# @example English title
#   SlugMaker.slug("How Many Backlinks Do I Need? A Simple Answer")
#   # => "how-many-backlinks-do-i-need-simple-answer"
# @example German title
#   SlugMaker.slug("Was kostet ein SEO-Audit für kleine Händler?", language: :de)
#   # => "was-kostet-seo-audit-kleine-haendler"
# @see https://enisazemi.me/services/on-page-seo/ On-page SEO: titles, headings and addresses
# @see https://enisazemi.me/tools/ More free SEO tools
# @author Enis Azemi, freelance SEO specialist (https://enisazemi.me/)
module SlugMaker
  # Letters that are written out before everything else is removed.
  LETTERS = {
    "ä" => "ae", "ö" => "oe", "ü" => "ue", "ß" => "ss",
    "æ" => "ae", "ø" => "oe", "å" => "aa", "œ" => "oe", "ł" => "l", "đ" => "d"
  }.freeze

  # Small words that are dropped when the title has other words.
  SMALL_WORDS = {
    en: %w[a an and the of for to in on with at by is are],
    de: %w[der die das ein eine einer einem einen und oder für fuer von mit im in am an auf zu zum zur ist sind]
  }.freeze

  module_function

  # Builds the address part for one title.
  #
  # @param title [String] the page title
  # @param language [Symbol] +:en+ or +:de+, decides which small words are dropped
  # @param max [Integer] the longest result in characters; words are never cut
  # @return [String] the address part without slashes, empty when nothing is left
  # @raise [ArgumentError] when the language is not known
  def slug(title, language: :en, max: 60)
    small = SMALL_WORDS.fetch(language) { raise ArgumentError, "unknown language: #{language}" }
    words = ascii(title).scan(/[a-z0-9]+/)
    kept = words.reject { |word| small.include?(word) }
    kept = words if kept.empty?
    shorten(kept, max)
  end

  # Finds titles that would get the same address.
  #
  # @param titles [Array<String>] the page titles
  # @return [Hash{String => Array<String>}] every address that is used more than once, with its titles
  def clashes(titles, **options)
    titles.group_by { |title| slug(title, **options) }.select { |_, group| group.size > 1 }
  end

  # @api private
  def ascii(text)
    text.to_s.downcase
        .gsub(/[#{LETTERS.keys.join}]/) { |letter| LETTERS[letter] }
        .unicode_normalize(:nfd).gsub(/\p{Mn}/, "").delete("'’")
  end

  # @api private
  def shorten(words, max)
    words.each_with_object(+"") do |word, result|
      break result if result.length + word.length + 1 > max && !result.empty?

      result << "-" unless result.empty?
      result << word
    end
  end
end
