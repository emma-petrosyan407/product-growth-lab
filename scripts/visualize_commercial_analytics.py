from pathlib import Path
import textwrap

import pandas as pd
import numpy as np
import matplotlib

matplotlib.use("Agg")

import matplotlib.pyplot as plt

DATA = Path("data/processed/analytics")
OUTPUT = Path("reports/figures")

OUTPUT.mkdir(parents=True, exist_ok=True)

plt.style.use("seaborn-v0_8-whitegrid")

BLUE = "#2563EB"
TEAL = "#0D9488"
GRAY = "#94A3B8"


def save_chart(fig, filename):
    fig.tight_layout()
    fig.savefig(
        OUTPUT / filename,
        dpi=180,
        bbox_inches="tight"
    )
    plt.close(fig)
    print(f"Created: {filename}")


# 1. RFM segmentation

rfm = pd.read_csv(
    DATA / "rfm_segment_summary.csv"
).sort_values("revenue_share_pct")

x = np.arange(len(rfm))

fig, ax = plt.subplots(figsize=(12, 7))

ax.barh(
    x - 0.18,
    rfm["customer_share_pct"],
    height=0.35,
    color=GRAY,
    label="Customer share"
)

ax.barh(
    x + 0.18,
    rfm["revenue_share_pct"],
    height=0.35,
    color=TEAL,
    label="Revenue share"
)

ax.set_yticks(x)
ax.set_yticklabels(rfm["segment"])
ax.set_xlabel("Share, %")
ax.set_title("RFM Segmentation — Customer and Revenue Shares")
ax.legend()

save_chart(fig, "10_rfm_segmentation.png")


# 2. Lorenz curve

customers = pd.read_csv(
    DATA / "revenue_concentration.csv"
)

revenue = np.sort(
    customers["revenue"].to_numpy()
)

population_share = np.linspace(
    0, 1, len(revenue) + 1
)

revenue_share = np.insert(
    np.cumsum(revenue) / revenue.sum(),
    0, 0
)

n = len(revenue)

gini = (
    2 * np.sum(np.arange(1, n + 1) * revenue)
    / (n * revenue.sum())
    - (n + 1) / n
)

fig, ax = plt.subplots(figsize=(8, 7))

ax.plot(
    [0, 100], [0, 100],
    linestyle="--",
    color=GRAY,
    label="Perfect equality"
)

ax.plot(
    population_share * 100,
    revenue_share * 100,
    color=TEAL,
    linewidth=3,
    label=f"Lorenz curve (Gini = {gini:.4f})"
)

ax.fill_between(
    population_share * 100,
    revenue_share * 100,
    population_share * 100,
    color=TEAL,
    alpha=0.12
)

ax.set_xlabel("Cumulative customer share, %")
ax.set_ylabel("Cumulative revenue share, %")
ax.set_title("Customer Revenue Concentration")
ax.legend()

save_chart(fig, "11_lorenz_curve.png")


# 3. ABC analysis

customer_abc = pd.read_csv(
    DATA / "customer_abc_summary.csv"
).set_index("abc_class").reindex(["A", "B", "C"])

product_abc = pd.read_csv(
    DATA / "product_abc_summary.csv"
).set_index("abc_class").reindex(["A", "B", "C"])

x = np.arange(3)

fig, ax = plt.subplots(figsize=(10, 6))

ax.bar(
    x - 0.2,
    customer_abc["customer_share_pct"],
    width=0.4,
    color=BLUE,
    label="Customer share"
)

ax.bar(
    x + 0.2,
    product_abc["product_share_pct"],
    width=0.4,
    color=TEAL,
    label="Product share"
)

ax.set_xticks(x)
ax.set_xticklabels(["Class A", "Class B", "Class C"])
ax.set_ylabel("Share, %")
ax.set_title("ABC Analysis — Customers vs Products")
ax.legend()

save_chart(fig, "12_abc_analysis.png")


# 4. Top products

products = pd.read_csv(
    DATA / "product_analytics.csv",
    dtype={"item_id": str}
)

top = products.nlargest(
    10, "revenue"
).sort_values("revenue")

labels = [
    f"{name} [{sku}]"
    for name, sku in zip(
        top["product_name"], top["item_id"]
    )
]

fig, ax = plt.subplots(figsize=(13, 7))

bars = ax.barh(
    labels,
    top["revenue"],
    color=BLUE
)

ax.bar_label(
    bars,
    labels=[
        f"${v:,.0f}" for v in top["revenue"]
    ],
    padding=4
)

ax.set_xlim(0, top["revenue"].max() * 1.2)
ax.set_xlabel("Revenue, USD")
ax.set_title("Top 10 Products by Revenue")

save_chart(fig, "13_top_products.png")


# 5. Cross-sell opportunities

pairs = pd.read_csv(
    DATA / "cross_sell_candidates.csv",
    dtype={"item_a": str, "item_b": str}
)

assert len(pairs) == 87

top_pairs = pairs.nlargest(
    10, "pair_orders"
).sort_values("pair_orders")

labels = [
    textwrap.fill(
        f"{a} [{ida}] + {b} [{idb}]",
        width=50
    )
    for a, ida, b, idb in zip(
        top_pairs["product_a"],
        top_pairs["item_a"],
        top_pairs["product_b"],
        top_pairs["item_b"]
    )
]

fig, ax = plt.subplots(figsize=(14, 10))

bars = ax.barh(
    labels,
    top_pairs["pair_orders"],
    color=TEAL
)

ax.bar_label(
    bars,
    labels=[
        f"{n} orders | Lift {lift:.2f}"
        for n, lift in zip(
            top_pairs["pair_orders"],
            top_pairs["lift"]
        )
    ],
    padding=5,
    fontsize=9
)

ax.set_xlim(
    0, top_pairs["pair_orders"].max() * 1.65
)

ax.set_xlabel("Joint orders")
ax.set_title("Cross-sell Candidates by Joint Purchase Frequency")

save_chart(fig, "14_cross_sell_opportunities.png")

print("\nCOMMERCIAL VISUALIZATION: SUCCESS")
