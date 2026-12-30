package me.enisazemi.robots;

/** Runs without a test library: java -ea me.enisazemi.robots.RobotsRulesCheck */
final class RobotsRulesCheck {
    public static void main(String[] args) {
        assert RobotsRules.of().mayIndex();
        assert RobotsRules.of(null, "").mayFollow();
        assert !RobotsRules.of("index, follow", "NoIndex").mayIndex();
        assert !RobotsRules.of("none").mayFollow() && !RobotsRules.of("none").mayIndex();
        assert !RobotsRules.of("max-snippet:0").mayShowSnippet();
        assert RobotsRules.of("max-snippet:-1").mayShowSnippet();
        assert RobotsRules.of("noindex").explain().equals("Not in search results. Links are followed.");
        System.out.println("all checks passed");
    }
}
