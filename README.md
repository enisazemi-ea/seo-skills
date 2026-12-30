# SlugMaker

A small Ruby module that turns page titles into short web addresses. It writes out German umlauts, drops small words and never cuts a word in half.

    require_relative "lib/slug_maker"

    SlugMaker.slug("How Many Backlinks Do I Need? A Simple Answer")
    # => "how-many-backlinks-do-i-need-simple-answer"

    SlugMaker.slug("Was kostet ein SEO-Audit für kleine Händler?", language: :de)
    # => "was-kostet-seo-audit-kleine-haendler"

It also finds titles that would get the same address:

    SlugMaker.clashes(["SEO Audit", "The SEO audit", "Prices"])
    # => {"seo-audit"=>["SEO Audit", "The SEO audit"]}

## Three rules for good addresses

1. Decide the address before the page goes online. A later change needs a redirect.
2. Leave out the year. The page can be updated, the address stays.
3. Two pages with nearly the same address often want the same search. Check whether one page is enough.

## Install

Copy `lib/slug_maker.rb` into your project. It has no dependencies and needs Ruby 2.7 or newer.

Made by [Enis Azemi](https://enisazemi.me/), a freelance SEO specialist. Titles, headings and addresses are part of [on-page SEO](https://enisazemi.me/services/on-page-seo/). The code was written with the help of an AI assistant and has tests.
