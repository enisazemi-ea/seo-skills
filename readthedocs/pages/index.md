# SEO skills

Three small Python scripts for questions that come up in SEO work every week. An AI coding agent can run them, because each one has a `SKILL.md` with instructions. You can also run them yourself in the terminal.

| Question | Script |
|---|---|
| Why is this page not in Google? | [Check one page](seo-page-check.md) |
| Are the links from last month still there? | [Check a list of backlinks](backlink-check.md) |
| Why does Google show the wrong language? | [Check hreflang tags](hreflang-check.md) |

## Install

For agents that support the `SKILL.md` format:

```bash
npx skills add enisazemi-ea/seo-skills
```

Or download the repository and run a script directly. Python 3.8 or newer is enough, there are no packages to install.

```bash
git clone https://github.com/enisazemi-ea/seo-skills
cd seo-skills
python3 skills/seo-page-check/scripts/page_check.py https://example.com/
```

## What the scripts read

Only the pages that you name, plus `robots.txt` and the sitemap. They send nothing anywhere else. They read the HTML as the server sends it, without JavaScript, so a page that is built in the browser can look worse here than it is.

## No terminal at hand?

- The page check also runs in the browser: [free SEO check of one page](https://enisazemi.me/tools/website-check/)
- New hreflang tags: [hreflang generator](https://enisazemi.me/tools/hreflang-generator/)
- Everything else that is free: [all tools](https://enisazemi.me/tools/)

## Who made this

[Enis Azemi](https://enisazemi.me/), freelance SEO and link building specialist in New York. The scripts and texts were written with the help of an AI assistant. MIT license.
