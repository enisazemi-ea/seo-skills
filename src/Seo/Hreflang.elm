module Seo.Hreflang exposing (Problem(..), check, explain)

{-| Check hreflang codes of a website in several languages.

@docs Problem, check, explain

-}


{-| What is wrong with a code.

  - `Empty`: there is no code.
  - `BadForm`: not a language, or a language and a country, such as `en` or `en-us`.
  - `UnitedKingdom`: the country is written `uk`. The right code is `gb`.
  - `NotACountry`: `eu` is a region and not a country.

-}
type Problem
    = Empty
    | BadForm
    | UnitedKingdom
    | NotACountry


{-| Check one code. The result is the code in small letters.

    check "de-AT" == Ok "de-at"

    check "x-default" == Ok "x-default"

    check "en-uk" == Err UnitedKingdom

The function knows the form and the usual mistakes. It does not know every
language and country of the world.

-}
check : String -> Result Problem String
check text =
    let
        code =
            String.toLower (String.trim text)
    in
    if String.isEmpty code then
        Err Empty

    else if code == "x-default" then
        Ok code

    else
        case String.split "-" code of
            [ language ] ->
                if letters 2 3 language then
                    Ok code

                else
                    Err BadForm

            [ language, second ] ->
                if not (letters 2 3 language) then
                    Err BadForm

                else if letters 4 4 second then
                    Ok code

                else
                    country second |> Result.map (always code)

            [ language, script, third ] ->
                if letters 2 3 language && letters 4 4 script then
                    country third |> Result.map (always code)

                else
                    Err BadForm

            _ ->
                Err BadForm


{-| A short English text for a report.

    explain UnitedKingdom == "the country code of the United Kingdom is gb, not uk"

-}
explain : Problem -> String
explain problem =
    case problem of
        Empty ->
            "the code is empty"

        BadForm ->
            "write a language, or a language and a country: en or en-us"

        UnitedKingdom ->
            "the country code of the United Kingdom is gb, not uk"

        NotACountry ->
            "eu is not a country: use the language alone"


country : String -> Result Problem ()
country text =
    if not (letters 2 2 text) then
        Err BadForm

    else if text == "uk" then
        Err UnitedKingdom

    else if text == "eu" then
        Err NotACountry

    else
        Ok ()


letters : Int -> Int -> String -> Bool
letters low high text =
    let
        size =
            String.length text
    in
    size >= low && size <= high && String.all Char.isLower text
