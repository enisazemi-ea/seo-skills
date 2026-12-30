# SEO skills

Three small SEO checks for AI coding agents and for the terminal. Each one is a folder with a `SKILL.md` and one Python script without dependencies. The agent reads the instructions, runs the script and explains the result. You can also run the scripts yourself.

| Skill | What it does |
|---|---|
| [seo-page-check](skills/seo-page-check) | 16 basics of one page: status, redirects, noindex, title, canonical, structured data, robots.txt, sitemap |
| [backlink-check](skills/backlink-check) | Opens a list of pages and says which backlinks are live, followed and open to Google |
| [hreflang-check](skills/hreflang-check) | Wrong codes, missing return links and canonicals on multilingual websites |

## Install

With the [skills](https://www.npmjs.com/package/skills) command, for agents that support the `SKILL.md` format:

```bash
npx skills add enisazemi-ea/seo-skills
```

Or copy a folder from `skills/` into the skills folder of your agent.

## Use without an agent

```bash
python3 skills/seo-page-check/scripts/page_check.py https://example.com/
python3 skills/backlink-check/scripts/link_check.py example.com links.csv > result.csv
python3 skills/hreflang-check/scripts/hreflang_check.py https://example.com/en/
```

Python 3.8 or newer is enough. The scripts only read the pages that you name, plus `robots.txt` and the sitemap. They send nothing anywhere else.

## For Kubernetes

[`kyverno/ingress-robots-header`](kyverno/ingress-robots-header) is a Kyverno policy that reports open test websites and live websites with a noindex header.

## For Go programs

The folder [seocheck](seocheck) is a Go package that checks canonical addresses and hreflang codes in your own tests: `go get github.com/enisazemi-ea/seo-skills/seocheck`.

## Limits

The scripts read the HTML as the server sends it, without JavaScript. They do not know whether a page is in the Google index and do not measure rankings. Look at the page yourself before you act on a WARN or FAIL.

## Documentation and data

- [Documentation as a website](https://docs.page/enisazemi-ea/seo-skills)
- [Notebook: what 177 websites with directory links look like in the new Domain Rating](https://nbviewer.org/github/enisazemi-ea/seo-skills/blob/main/notebooks/dr4-directory-backlinks.ipynb)

## Tests

```bash
python3 -m unittest discover tests
```

## Author

[Enis Azemi](https://enisazemi.me/), freelance SEO and link building specialist in New York. The scripts and texts were written with the help of an AI assistant and tested against the pages in `tests`. More free tools: https://enisazemi.me/tools/

MIT license.
