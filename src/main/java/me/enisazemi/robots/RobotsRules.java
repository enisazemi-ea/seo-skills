package me.enisazemi.robots;

import java.util.Collections;
import java.util.LinkedHashSet;
import java.util.Locale;
import java.util.Set;

/**
 * The robots rules of one page, joined from the meta tag and the X-Robots-Tag header.
 * Objects of this class do not change.
 */
public final class RobotsRules {

    private final Set<String> words;

    private RobotsRules(Set<String> words) {
        this.words = Collections.unmodifiableSet(words);
    }

    /**
     * Joins any number of rule texts, for example the content of the meta tag and the header.
     *
     * @param values rule texts such as {@code "noindex, nofollow"}; {@code null} and empty texts
     *               count as "no rule"
     * @return the joined rules
     */
    public static RobotsRules of(String... values) {
        Set<String> words = new LinkedHashSet<>();
        for (String value : values) {
            if (value == null) {
                continue;
            }
            for (String part : value.toLowerCase(Locale.ROOT).split(",")) {
                String word = part.trim();
                if (word.equals("none")) {
                    words.add("noindex");
                    words.add("nofollow");
                } else if (!word.isEmpty()) {
                    words.add(word);
                }
            }
        }
        return new RobotsRules(words);
    }

    /**
     * Says whether the page may appear in search results.
     *
     * @return {@code false} when any text contains noindex or none
     */
    public boolean mayIndex() {
        return !words.contains("noindex");
    }

    /**
     * Says whether search engines may follow the links of the page.
     *
     * @return {@code false} when any text contains nofollow or none
     */
    public boolean mayFollow() {
        return !words.contains("nofollow");
    }

    /**
     * Says whether a text preview may be shown in search results.
     *
     * @return {@code false} for nosnippet and for max-snippet:0
     */
    public boolean mayShowSnippet() {
        return !words.contains("nosnippet") && !words.contains("max-snippet:0");
    }

    /**
     * Returns every rule once, in small letters and in the order in which it was found.
     *
     * @return a set that cannot be changed
     */
    public Set<String> words() {
        return words;
    }

    /**
     * Explains the result in one or two short sentences for a report.
     *
     * @return the explanation in English
     */
    public String explain() {
        return (mayIndex() ? "May appear in search results." : "Not in search results.")
                + (mayFollow() ? " Links are followed." : " Links are not followed.");
    }
}
