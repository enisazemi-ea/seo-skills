package seocheck

import (
	"errors"
	"fmt"
	"testing"
)

func TestCanonical(t *testing.T) {
	for _, c := range []struct {
		page, canonical string
		want            Verdict
	}{
		{"https://example.com/a/", "https://example.com/a/", Self},
		{"https://example.com", "https://example.com/", Self},
		{"https://example.com/a/", "", Missing},
		{"https://example.com/a/", "http://www.example.com/a", Variant},
		{"https://example.com/a/", "https://example.com/b/", Other},
		{"https://example.com/a?p=2", "https://example.com/a", Other},
		{"https://example.com/a/", "/a/", Invalid},
	} {
		if got := Canonical(c.page, c.canonical); got != c.want {
			t.Errorf("Canonical(%q, %q) = %v, want %v", c.page, c.canonical, got, c.want)
		}
	}
}

func TestHreflang(t *testing.T) {
	for code, want := range map[string]error{
		"en": nil, "de-AT": nil, "x-default": nil, "zh-hant": nil, "zh-hant-tw": nil,
		"": ErrEmpty, "en-uk": ErrUK, "en-eu": ErrRegional, "en_us": ErrFormat, "english": ErrFormat, "us-": ErrFormat,
	} {
		if got := Hreflang(code); !errors.Is(got, want) {
			t.Errorf("Hreflang(%q) = %v, want %v", code, got, want)
		}
	}
}

func ExampleCanonical() {
	fmt.Println(Canonical("https://example.com/offer/", "https://example.com/offer"))
	// Output: small mistake: http, www or trailing slash differs
}

func ExampleHreflang() {
	fmt.Println(Hreflang("en-uk"))
	// Output: the country code of the United Kingdom is gb, not uk
}
