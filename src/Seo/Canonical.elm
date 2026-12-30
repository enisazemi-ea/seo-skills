module Seo.Canonical exposing (Verdict(..), check, explain)

{-| Compare the address of a page with the address in its canonical tag.

A canonical tag tells search engines which address of a page is the main one.
When it names a different page, Google can leave your page out of the index.

@docs Verdict, check, explain

-}

import Url exposing (Url)


{-| The result of a check.

  - `Missing`: the page has no canonical address.
  - `Self`: the page points to itself.
  - `Variant`: the same page, but http and https, www or the trailing slash differ.
  - `Other`: the tag names a different page.
  - `Invalid`: one of the two is not a full address with http or https.

-}
type Verdict
    = Missing
    | Self
    | Variant
    | Other
    | Invalid


{-| Check one page. The first address is the page, the second one comes from the
canonical tag.

    check
        { page = "https://example.com/offer/"
        , canonical = "https://example.com/offer"
        }
        == Variant

-}
check : { page : String, canonical : String } -> Verdict
check { page, canonical } =
    if String.isEmpty (String.trim canonical) then
        Missing

    else
        case ( parse page, parse canonical ) of
            ( Just a, Just b ) ->
                if exact a == exact b then
                    Self

                else if loose a == loose b then
                    Variant

                else
                    Other

            _ ->
                Invalid


{-| A short English text for a report.

    explain Self == "fine: points to itself"

-}
explain : Verdict -> String
explain verdict =
    case verdict of
        Missing ->
            "missing: add a canonical tag"

        Self ->
            "fine: points to itself"

        Variant ->
            "small mistake: http, www or trailing slash differs"

        Other ->
            "other page: Google may drop this page"

        Invalid ->
            "invalid: write full addresses with https"


parse : String -> Maybe Url
parse text =
    Url.fromString (String.trim text)


exact : Url -> String
exact url =
    protocol url ++ "://" ++ host url ++ port_ url ++ slash url.path ++ query url


loose : Url -> String
loose url =
    withoutWww (host url) ++ port_ url ++ withoutSlash url.path ++ query url


protocol : Url -> String
protocol url =
    case url.protocol of
        Url.Http ->
            "http"

        Url.Https ->
            "https"


host : Url -> String
host url =
    String.toLower url.host


port_ : Url -> String
port_ url =
    case url.port_ of
        Just number ->
            ":" ++ String.fromInt number

        Nothing ->
            ""


query : Url -> String
query url =
    case url.query of
        Just text ->
            "?" ++ text

        Nothing ->
            ""


slash : String -> String
slash path =
    if String.isEmpty path then
        "/"

    else
        path


withoutSlash : String -> String
withoutSlash path =
    if String.endsWith "/" path then
        String.dropRight 1 path

    else
        path


withoutWww : String -> String
withoutWww name =
    if String.startsWith "www." name then
        String.dropLeft 4 name

    else
        name
