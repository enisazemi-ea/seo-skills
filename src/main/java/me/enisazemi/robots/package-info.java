/**
 * Reads the robots rules of one page and says in plain words what a search engine may do with it.
 *
 * <p>A page can carry robots rules in three places: the meta tag in the source code, the
 * X-Robots-Tag header of the server and the robots.txt file. When the first two disagree, the
 * stricter rule wins. This package joins them. It does not read robots.txt, because that file
 * decides about crawling and not about the index.</p>
 *
 * <p>Typical use: a test before every release that fails when an important page carries noindex.</p>
 *
 * <pre>{@code
 * RobotsRules rules = RobotsRules.of("index, follow", "noindex");
 * rules.mayIndex();  // false, the header is stricter
 * rules.explain();   // "Not in search results. Links are followed."
 * }</pre>
 *
 * <h2>The same question without code</h2>
 * <ul>
 *   <li><a href="https://enisazemi.me/tools/website-check/">Free website check</a>: reads the robots
 *       rules, the title and the canonical tag of a live page.</li>
 *   <li><a href="https://enisazemi.me/services/technical-seo/">Technical SEO</a>: what else can keep
 *       a page out of the index.</li>
 * </ul>
 *
 * <p>Written by <a href="https://enisazemi.me/">Enis Azemi</a>, a freelance SEO specialist, with the
 * help of an AI assistant. MIT license.</p>
 */
package me.enisazemi.robots;
