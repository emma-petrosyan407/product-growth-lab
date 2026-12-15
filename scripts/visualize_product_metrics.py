from pathlib import Path

import pandas as pd
import matplotlib

matplotlib.use("Agg")

import matplotlib.pyplot as plt
import matplotlib.dates as mdates

DATA = Path("data/processed/analytics")
OUTPUT = Path("reports/figures")

OUTPUT.mkdir(parents=True, exist_ok=True)

plt.style.use("seaborn-v0_8-whitegrid")

BLUE = "#2563EB"
GREEN = "#0D9488"
RED = "#DC2626"


def save_chart(fig, filename):
    fig.tight_layout()
    fig.savefig(
        OUTPUT / filename,
        dpi=180,
        bbox_inches="tight"
    )
    plt.close(fig)
    print(f"Created: {filename}")


# 1. Daily revenue

daily = pd.read_csv(
    DATA / "daily_metrics.csv",
    parse_dates=["event_date"]
)

fig, ax = plt.subplots(figsize=(12, 5))

ax.plot(
    daily["event_date"],
    daily["revenue"],
    color=BLUE,
    alpha=0.45,
    label="Daily revenue"
)

ax.plot(
    daily["event_date"],
    daily["revenue_ma7"],
    color=GREEN,
    linewidth=2.5,
    label="7-day moving average"
)

ax.set_title("Daily Adjusted Revenue")
ax.set_ylabel("Revenue, USD")
ax.legend()

fig.autofmt_xdate()

save_chart(fig, "01_daily_revenue.png")


# 2. Daily active users

fig, ax = plt.subplots(figsize=(12, 5))

ax.plot(
    daily["event_date"],
    daily["dau"],
    color=BLUE,
    alpha=0.45,
    label="DAU"
)

ax.plot(
    daily["event_date"],
    daily["dau_ma7"],
    color=GREEN,
    linewidth=2.5,
    label="7-day moving average"
)

ax.set_title("Daily Active Users")
ax.set_ylabel("Unique user IDs")
ax.legend()

fig.autofmt_xdate()

save_chart(fig, "02_daily_active_users.png")


# 3. Transaction quality

quality = pd.read_csv(
    DATA / "daily_revenue_quality.csv",
    parse_dates=["event_date"]
)

fig, ax = plt.subplots(figsize=(12, 5))

ax.plot(
    quality["event_date"],
    quality["missing_id_pct"],
    color=RED,
    linewidth=2
)

ax.axvline(
    pd.Timestamp("2021-01-26"),
    linestyle="--",
    color="gray",
    label="January 26"
)

ax.set_title("Missing Transaction ID Rate")
ax.set_ylabel("Missing IDs, %")
ax.set_ylim(0, 105)
ax.legend()

fig.autofmt_xdate()

save_chart(fig, "03_transaction_quality.png")


# 4. Full funnel

full = pd.read_csv(
    DATA / "full_funnel.csv"
)

fig, ax = plt.subplots(figsize=(10, 6))

bars = ax.barh(
    full["stage"],
    full["sessions"],
    color=BLUE
)

ax.bar_label(bars, fmt="%.0f", padding=4)
ax.invert_yaxis()
ax.set_xlim(0, full["sessions"].max() * 1.18)

ax.set_title("Full Sequential Funnel")
ax.set_xlabel("Sessions")

save_chart(fig, "04_full_funnel.png")


# 5. Checkout funnel

checkout = pd.read_csv(
    DATA / "checkout_funnel.csv"
)

fig, ax = plt.subplots(figsize=(10, 5))

bars = ax.barh(
    checkout["stage"],
    checkout["sessions"],
    color=GREEN
)

ax.bar_label(bars, fmt="%.0f", padding=4)
ax.invert_yaxis()
ax.set_xlim(0, checkout["sessions"].max() * 1.18)

ax.set_title("Checkout Funnel")
ax.set_xlabel("Sessions")

save_chart(fig, "05_checkout_funnel.png")


# 6. Acquisition efficiency

channels = pd.read_csv(
    DATA / "acquisition_metrics.csv"
)

channels = channels[
    channels["sessions"] >= 1000
].copy()

channels["channel"] = (
    channels["source"] + " / " + channels["medium"]
)

channels = channels.sort_values(
    "revenue_per_session"
)

fig, ax = plt.subplots(figsize=(12, 6))

bars = ax.barh(
    channels["channel"],
    channels["revenue_per_session"],
    color=BLUE
)

ax.bar_label(bars, fmt="$%.2f", padding=4)
ax.set_xlim(
    0,
    channels["revenue_per_session"].max() * 1.2
)

ax.set_title("Revenue per Session by First Acquisition Source")
ax.set_xlabel("Adjusted revenue per session, USD")

save_chart(fig, "06_acquisition_efficiency.png")


print("\nPRODUCT VISUALIZATION: SUCCESS")
