# Check hreflang tags

Most hreflang tags fail for one reason: the other page does not link back. This script follows every tag and looks for it.

Hreflang only works when all versions name each other. The script reads one page, follows every address in its hreflang tags and checks whether that page links back.

## Steps

1. Take a page that exists in all languages, for example the homepage and one deeper page. A template mistake often shows only on deeper pages.
2. Run the script:

   ```bash
   python3 skills/hreflang-check/scripts/hreflang_check.py https://example.com/en/page/
   ```

3. Read the list of problems at the end. Fix them in this order:
   1. Addresses that answer with an error or redirect.
   2. Versions without a link back. Both tags are ignored until the return link exists.
   3. Codes that do not exist. `en-UK` has to be `en-GB`, and a country alone (`de-` or `-AT`) is not allowed. The language comes first.
   4. Canonicals: each language version needs a canonical to itself, not to the English page.
4. Run it again from another language version. The tags have to be the same on all of them.

## Good to know

- Tags can stand in the HTML, in the HTTP header or in the XML sitemap. The script reads the first two. If it finds no tags, look into the sitemap.
- `x-default` is optional. It names the page for everybody who fits no other version.
- Hreflang does not translate and does not bring rankings. It only helps Google to pick the right version.
- Google does not support `es-419` for Latin America. Use `es` or one tag per country.
- Google on localized versions: [developers.google.com/search/docs/specialty/international/localized-versions](https://developers.google.com/search/docs/specialty/international/localized-versions)

To write new tags: [enisazemi.me/tools/hreflang-generator/](https://enisazemi.me/tools/hreflang-generator/)
