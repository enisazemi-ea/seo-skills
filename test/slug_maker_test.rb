# frozen_string_literal: true

require "minitest/autorun"
require_relative "../lib/slug_maker"

class SlugMakerTest < Minitest::Test
  def test_english
    assert_equal "how-many-backlinks-do-i-need-simple-answer", SlugMaker.slug("How Many Backlinks Do I Need? A Simple Answer")
  end

  def test_german
    assert_equal "was-kostet-seo-audit-kleine-haendler", SlugMaker.slug("Was kostet ein SEO-Audit für kleine Händler?", language: :de)
  end

  def test_accents_and_apostrophes
    assert_equal "cafe-owners-guide", SlugMaker.slug("The Café Owner’s Guide")
  end

  def test_only_small_words
    assert_equal "to-the", SlugMaker.slug("To the")
  end

  def test_length_never_cuts_a_word
    assert_equal "one-two", SlugMaker.slug("one two three", max: 9)
  end

  def test_clashes
    assert_equal({ "seo-audit" => ["SEO Audit", "The SEO audit"] }, SlugMaker.clashes(["SEO Audit", "The SEO audit", "Prices"]))
  end

  def test_unknown_language
    assert_raises(ArgumentError) { SlugMaker.slug("x", language: :fr) }
  end
end
