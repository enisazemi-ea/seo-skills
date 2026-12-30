# Robots Rules

A small Java class that joins the robots meta tag and the X-Robots-Tag header of a page and says what a search engine may do with it. No dependencies, Java 8 or newer.

```java
RobotsRules rules = RobotsRules.of("index, follow", "noindex");
rules.mayIndex();  // false, the header is stricter
rules.explain();   // "Not in search results. Links are followed."
```

Use it in a test before every release, so that an important page never goes online with noindex.

Get it through [JitPack](https://jitpack.io/#enisazemi-ea/seo-skills/java-SNAPSHOT). Made by [Enis Azemi](https://enisazemi.me/), freelance SEO specialist. MIT license.
