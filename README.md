# SEO checks for Elm

Two small modules for websites that are built with Elm, for example with a static site generator:

- `Seo.Canonical` compares the address of a page with its canonical tag.
- `Seo.Hreflang` checks language codes such as `en-gb` or `de-at`.

```elm
import Seo.Canonical as Canonical
import Seo.Hreflang as Hreflang

Canonical.check
    { page = "https://example.com/offer/"
    , canonical = "https://example.com/offer"
    }
--> Canonical.Variant

Hreflang.check "en-uk"
--> Err Hreflang.UnitedKingdom
```

Put the checks into the function that builds your head tags, or into your tests. A wrong canonical tag or language code is hard to see in the browser, and Google does not send a message for every mistake.

## The same checks without code

- [Free website check](https://enisazemi.me/tools/website-check/): reads the canonical tag, the title and the robots rules of a live page.
- [Hreflang generator](https://enisazemi.me/tools/hreflang-generator/): writes the complete set of tags for several languages.

Made by [Enis Azemi](https://enisazemi.me/), freelance SEO specialist, with the help of an AI assistant. The same checks exist [for Go](https://pkg.go.dev/github.com/enisazemi-ea/seo-skills/seocheck).
