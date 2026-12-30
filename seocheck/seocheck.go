// Package seocheck has two small checks that go wrong often on real websites:
// canonical addresses and hreflang codes.
//
// [Canonical] compares the address of a page with the address in its canonical
// tag and says whether the page points to itself, differs only in a small
// detail (http, www, a trailing slash) or points to another page. Google can
// leave a page out of its index when the canonical tag names a different one.
//
// [Hreflang] checks one language code. The most common mistakes are "en-uk"
// instead of "en-gb" and a country without a language.
//
// The package reads nothing from the network. You pass the values in, for
// example from your own crawler or from a template test.
//
// The same checks exist without code:
//
//   - The website check at https://enisazemi.me/tools/website-check/ reads the
//     canonical tag, the title and the robots rules of a live page.
//   - The hreflang generator at https://enisazemi.me/tools/hreflang-generator/
//     writes the complete set of tags for several languages.
//
// Written by Enis Azemi, a freelance SEO specialist: https://enisazemi.me/
package seocheck

import (
	"errors"
	"net/url"
	"strings"
)

// Verdict is the result of [Canonical].
type Verdict int

const (
	// Missing means that the page has no canonical address.
	Missing Verdict = iota
	// Self means that the page points to itself.
	Self
	// Variant means that both addresses are the same page, but they differ
	// in http and https, in www or in the trailing slash.
	Variant
	// Other means that the canonical tag names a different page.
	Other
	// Invalid means that one of the two addresses is not a full address.
	Invalid
)

// String returns a short text for reports.
func (v Verdict) String() string {
	switch v {
	case Missing:
		return "missing: add a canonical tag"
	case Self:
		return "fine: points to itself"
	case Variant:
		return "small mistake: http, www or trailing slash differs"
	case Other:
		return "other page: Google may drop this page"
	}
	return "invalid: write full addresses with https"
}

// Canonical compares a page address with the address in its canonical tag.
func Canonical(page, canonical string) Verdict {
	canonical = strings.TrimSpace(canonical)
	if canonical == "" {
		return Missing
	}
	p, ok1 := parse(page)
	c, ok2 := parse(canonical)
	if !ok1 || !ok2 {
		return Invalid
	}
	if exact(p) == exact(c) {
		return Self
	}
	if loose(p) == loose(c) {
		return Variant
	}
	return Other
}

func parse(s string) (*url.URL, bool) {
	u, err := url.Parse(strings.TrimSpace(s))
	if err != nil || u.Host == "" || (u.Scheme != "http" && u.Scheme != "https") {
		return nil, false
	}
	return u, true
}

func exact(u *url.URL) string {
	path := u.EscapedPath()
	if path == "" {
		path = "/"
	}
	return u.Scheme + "://" + strings.ToLower(u.Host) + path + "?" + u.RawQuery
}

func loose(u *url.URL) string {
	host := strings.TrimPrefix(strings.ToLower(u.Host), "www.")
	return host + strings.TrimSuffix(u.EscapedPath(), "/") + "?" + u.RawQuery
}

// Errors that [Hreflang] returns.
var (
	ErrEmpty    = errors.New("the code is empty")
	ErrFormat   = errors.New("write a language, or a language and a country: en or en-us")
	ErrUK       = errors.New("the country code of the United Kingdom is gb, not uk")
	ErrRegional = errors.New("eu is not a country: use the language alone")
)

// Hreflang checks one hreflang value such as "en", "de-at", "zh-hant" or
// "x-default". It checks the form and the usual mistakes. It does not know
// every language and country of the world.
func Hreflang(code string) error {
	code = strings.ToLower(strings.TrimSpace(code))
	switch code {
	case "":
		return ErrEmpty
	case "x-default":
		return nil
	}
	if strings.Contains(code, "_") {
		return ErrFormat
	}
	parts := strings.Split(code, "-")
	if len(parts) > 3 || !letters(parts[0], 2, 3) {
		return ErrFormat
	}
	for i, p := range parts[1:] {
		script := i == 0 && letters(p, 4, 4)
		if !script && !letters(p, 2, 2) {
			return ErrFormat
		}
		switch p {
		case "uk":
			return ErrUK
		case "eu":
			return ErrRegional
		}
	}
	return nil
}

func letters(s string, min, max int) bool {
	if len(s) < min || len(s) > max {
		return false
	}
	for _, r := range s {
		if r < 'a' || r > 'z' {
			return false
		}
	}
	return true
}
