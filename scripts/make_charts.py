"""
make_charts.py
--------------
Generates the portfolio charts (PNG) in docs/charts/ directly from the
SQLite database, so every visual is reproducible from the queries.

Usage:
    python scripts/setup_database.py   # build data/awc.db first
    python scripts/make_charts.py

Requires: matplotlib
Author: Atif Arif
"""
import os
import sqlite3

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.ticker import FuncFormatter

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
DB = os.path.join(ROOT, "data", "awc.db")
OUT = os.path.join(ROOT, "docs", "charts")
os.makedirs(OUT, exist_ok=True)

# chocolate-themed palette
COCOA = "#5a3a1a"
CARAMEL = "#b8843f"
MILK = "#8a6a45"
CREAM = "#e6d2b5"
ACCENTS = ["#5a3a1a", "#8a6a45", "#b8843f", "#cda06a", "#e0c08a", "#a9764a"]

plt.rcParams.update({
    "font.size": 11,
    "axes.edgecolor": "#cbb89a",
    "axes.linewidth": 0.8,
    "axes.grid": True,
    "grid.color": "#ece3d3",
    "grid.linewidth": 0.8,
    "figure.facecolor": "white",
    "axes.facecolor": "white",
})

con = sqlite3.connect(DB)


def q(sql):
    return con.execute(sql).fetchall()


def millions(x, _):
    return f"{x/1e6:.1f}M"


def style_ax(ax, title):
    ax.set_title(title, fontsize=13, fontweight="bold", color=COCOA, pad=12)
    for s in ("top", "right"):
        ax.spines[s].set_visible(False)


# 1. Revenue by region (bar) -------------------------------------------------
rows = q("""SELECT g.Region, SUM(s.Amount) FROM sales s
            JOIN geo g ON s.GeoID=g.GeoID GROUP BY g.Region ORDER BY 2 DESC""")
labels = [r[0] for r in rows]
vals = [r[1] for r in rows]
fig, ax = plt.subplots(figsize=(7, 4.2))
bars = ax.bar(labels, vals, color=ACCENTS[:len(labels)], width=0.6)
ax.yaxis.set_major_formatter(FuncFormatter(millions))
total = sum(vals)
for b, v in zip(bars, vals):
    ax.text(b.get_x()+b.get_width()/2, v, f"{v/1e6:.1f}M\n({v/total*100:.0f}%)",
            ha="center", va="bottom", fontsize=10, color=COCOA, fontweight="bold")
ax.set_ylim(0, max(vals)*1.18)
style_ax(ax, "Revenue by Region")
ax.set_ylabel("Revenue")
fig.tight_layout()
fig.savefig(os.path.join(OUT, "revenue_by_region.png"), dpi=150)
plt.close(fig)

# 2. Category mix (donut) ----------------------------------------------------
rows = q("""SELECT pr.Category, SUM(s.Amount) FROM sales s
            JOIN products pr ON s.PID=pr.PID GROUP BY pr.Category ORDER BY 2 DESC""")
labels = [r[0] for r in rows]
vals = [r[1] for r in rows]
fig, ax = plt.subplots(figsize=(6, 5))
wedges, _, autot = ax.pie(
    vals, labels=labels, autopct=lambda p: f"{p:.0f}%",
    colors=ACCENTS[:len(labels)], startangle=90,
    wedgeprops=dict(width=0.42, edgecolor="white", linewidth=2),
    textprops=dict(color=COCOA, fontsize=11, fontweight="bold"),
    pctdistance=0.78)
for t in autot:
    t.set_color("white")
ax.set_title("Revenue Share by Category", fontsize=13, fontweight="bold",
             color=COCOA, pad=12)
ax.text(0, 0, f"{sum(vals)/1e6:.1f}M\ntotal", ha="center", va="center",
        fontsize=12, fontweight="bold", color=COCOA)
fig.tight_layout()
fig.savefig(os.path.join(OUT, "category_mix.png"), dpi=150)
plt.close(fig)

# 3. Monthly revenue trend (line) -------------------------------------------
rows = q("""SELECT strftime('%Y-%m', SaleDate), SUM(Amount) FROM sales
            GROUP BY 1 ORDER BY 1""")
months = [r[0] for r in rows]
vals = [r[1] for r in rows]
fig, ax = plt.subplots(figsize=(9, 4.2))
ax.plot(months, vals, marker="o", color=COCOA, linewidth=2.2,
        markerfacecolor=CARAMEL, markersize=6, markeredgecolor="white")
ax.fill_between(range(len(months)), vals, color=CREAM, alpha=0.55)
ax.yaxis.set_major_formatter(FuncFormatter(millions))
ax.set_xticks(range(len(months)))
ax.set_xticklabels(months, rotation=45, ha="right", fontsize=9)
style_ax(ax, "Monthly Revenue Trend (Jan 2021 - Mar 2022)")
ax.set_ylabel("Revenue")
fig.tight_layout()
fig.savefig(os.path.join(OUT, "monthly_trend.png"), dpi=150)
plt.close(fig)

import numpy as np

# 4. Top 10 products: revenue vs gross profit (grouped bars) -----------------
rows = q("""SELECT pr.Product, SUM(s.Amount) AS rev,
                   SUM(s.Amount) - SUM(s.Boxes*pr.Cost_per_box) AS profit
            FROM sales s JOIN products pr ON s.PID=pr.PID
            GROUP BY pr.PID, pr.Product ORDER BY rev DESC LIMIT 10""")
prods = [r[0] for r in rows]
rev = [r[1] for r in rows]
profit = [r[2] for r in rows]
y = np.arange(len(prods))
fig, ax = plt.subplots(figsize=(9, 5.5))
h = 0.4
ax.barh(y+h/2, rev, height=h, color=MILK, label="Revenue")
ax.barh(y-h/2, profit, height=h, color="#3d6b4f", label="Gross profit")
ax.set_yticks(y)
ax.set_yticklabels(prods, fontsize=10)
ax.invert_yaxis()
ax.xaxis.set_major_formatter(FuncFormatter(millions))
style_ax(ax, "Top 10 Products: Revenue vs Gross Profit")
ax.legend(frameon=False, loc="lower right")
fig.tight_layout()
fig.savefig(os.path.join(OUT, "revenue_vs_profit.png"), dpi=150)
plt.close(fig)

# 5. Profit margin % by product (highlights the margin spread) ---------------
rows = q("""SELECT pr.Product,
                   100.0*(SUM(s.Amount)-SUM(s.Boxes*pr.Cost_per_box))/SUM(s.Amount) AS margin
            FROM sales s JOIN products pr ON s.PID=pr.PID
            GROUP BY pr.PID, pr.Product ORDER BY margin DESC""")
names = [r[0] for r in rows]
margins = [r[1] for r in rows]
avg = sum(margins) / len(margins)
# color: green above portfolio avg, caramel below
cols = ["#3d6b4f" if m >= avg else "#c46b3f" for m in margins]
fig, ax = plt.subplots(figsize=(9, 8))
yy = np.arange(len(names))
ax.barh(yy, margins, color=cols, height=0.7)
ax.set_yticks(yy)
ax.set_yticklabels(names, fontsize=9)
ax.invert_yaxis()
ax.axvline(avg, color=COCOA, linestyle="--", linewidth=1.3)
ax.text(avg, len(names)-0.3, f" portfolio avg {avg:.0f}%", color=COCOA,
        fontsize=9, fontweight="bold", va="bottom")
ax.set_xlim(0, 100)
ax.set_xlabel("Gross margin %")
style_ax(ax, "Gross Margin by Product (green = above average, orange = below)")
fig.tight_layout()
fig.savefig(os.path.join(OUT, "margin_by_product.png"), dpi=150)
plt.close(fig)

con.close()
print("Charts written to", OUT)
