"""How sure are the middle prices? Draws 10,000 random samples per service."""
import numpy as np, pandas as pd
import matplotlib; matplotlib.use("Agg")
import matplotlib.pyplot as plt

d = pd.read_csv("prices.csv")
d = d[(d.currency == "USD")]
names = {
    "Link building, one link in the smallest package": "One link",
    "Local SEO, smallest monthly plan": "Local SEO, a month",
    "SEO audit, smallest size": "SEO audit, once",
    "Freelance or consultant time": "One hour of a freelancer",
    "SEO package, smallest monthly plan": "SEO package, a month",
}
rng = np.random.default_rng(2026)
rows = []
for k, label in names.items():
    p = d[d.service == k].price.to_numpy(float)
    m = np.median(rng.choice(p, (10000, len(p))), axis=1)
    lo, hi = np.percentile(m, [5, 95])
    rows.append((label, len(p), p.min(), np.median(p), p.max(), lo, hi, p))
fig, ax = plt.subplots(figsize=(9, 4.6), dpi=200)
plt.rcParams["font.family"] = "DejaVu Sans"
fig.patch.set_facecolor("white")
for i, (label, n, mn, md, mx, lo, hi, p) in enumerate(rows[::-1]):
    ax.plot([lo, hi], [i, i], color="#9db7e8", lw=11, solid_capstyle="round", zorder=1)
    ax.scatter(p, np.full(len(p), i), s=34, color="#2a4fa3", edgecolor="white", lw=1, zorder=3)
    ax.plot([md, md], [i - .27, i + .27], color="#0b1f4d", lw=2.4, zorder=4)
    ax.text(md, i + .33, f"${md:,.0f}", ha="center", va="bottom", fontsize=9, color="#0b1f4d")
ax.set_xscale("log")
ax.set_xticks([50, 100, 200, 500, 1000, 2000, 3000], ["$50", "$100", "$200", "$500", "$1,000", "$2,000", "$3,000"])
ax.minorticks_off()
ax.set_yticks(range(len(rows)), [f"{r[0]} ({r[1]})" for r in rows[::-1]])
ax.set_ylim(-.6, len(rows) - .3)
ax.grid(axis="x", color="#e6e9f0", lw=.8); ax.set_axisbelow(True)
for s in ("top", "right", "left"): ax.spines[s].set_visible(False)
ax.spines["bottom"].set_color("#c9cfdb"); ax.tick_params(length=0, labelsize=9, colors="#3b4356")
fig.tight_layout(); fig.savefig("middle-prices.png")
for r in rows: print(r[0], r[1], r[2], r[3], r[4], round(r[5]), round(r[6]))
