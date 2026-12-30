# seocheck

A Go package with two small SEO checks: canonical addresses and hreflang codes. No dependencies, no network.

```bash
go get github.com/enisazemi-ea/seo-skills/seocheck
```

```go
seocheck.Canonical("https://example.com/offer/", "https://example.com/offer")
// small mistake: http, www or trailing slash differs

seocheck.Hreflang("en-uk")
// the country code of the United Kingdom is gb, not uk
```

Good places to use it: a template test that runs before every release, or a crawler that you already have.
