from pathlib import Path

import pandas as pd
import numpy as np
import matplotlib

matplotlib.use("Agg")

import matplotlib.pyplot as plt

DATA = Path("data/processed/analytics")
OUTPUT = Path("reports/figures")

OUTPUT.mkdir(parents=True, exist_ok=True)

plt.style.use("seaborn-v0_8-whitegrid")


def save_chart(fig, filename):
    fig.tight_layout()
    fig.savefig(
        OUTPUT / filename,
        dpi=180,
        bbox_inches="tight"
    )
    plt.close(fig)
    print(f"Created: {filename}")


# 1. Cohort retention heatmap

cohort = pd.read_csv(
    DATA / "cohort_retention.csv"
)

assert len(cohort) == 434
assert cohort["cohort_week"].nunique() == 14

day_zero = cohort[cohort["day_number"] == 0]

assert (day_zero["retention_pct"] == 100).all()
assert day_zero["cohort_size"].sum() == 270154

days = [1, 2, 3, 5, 7, 10, 14, 21, 30]

matrix = cohort.pivot(
    index="cohort_week",
    columns="day_number",
    values="retention_pct"
).reindex(columns=days)

sizes = cohort.groupby(
    "cohort_week"
)["cohort_size"].first()

fig, ax = plt.subplots(figsize=(13, 8))

cmap = plt.get_cmap("YlGnBu").copy()
cmap.set_bad("#E5E7EB")

values = matrix.to_numpy(dtype=float)

im = ax.imshow(
    np.ma.masked_invalid(values),
    cmap=cmap,
    aspect="auto",
    vmin=0,
    vmax=np.nanmax(values)
)

ax.set_xticks(range(len(days)))
ax.set_xticklabels([f"D{d}" for d in days])

ax.set_yticks(range(len(matrix)))

ax.set_yticklabels([
    f"{week} | n={sizes.loc[week]:,}"
    for week in matrix.index
])

for i in range(len(matrix)):
    for j in range(len(days)):

        value = values[i, j]

        if np.isnan(value):
            label = "—"
            color = "#64748B"
        else:
            label = f"{value:.2f}%"
            color = (
                "white"
                if value > np.nanmax(values) * 0.6
                else "#111827"
            )

        ax.text(
            j, i, label,
            ha="center",
            va="center",
            fontsize=9,
            color=color
        )

ax.grid(False)

ax.set_title(
    "Weekly Cohort Retention — Exact Day",
    fontsize=15,
    pad=15
)

ax.set_xlabel("Days since first observed activity")
ax.set_ylabel("Cohort week and size")

fig.colorbar(
    im,
    ax=ax,
    label="Retention, %"
)

save_chart(fig, "07_retention_heatmap.png")


# 2. Retention curve

retention = pd.read_csv(
    DATA / "retention_metrics.csv"
)

fig, ax = plt.subplots(figsize=(10, 5))

ax.plot(
    retention["day_number"],
    retention["retention_pct"],
    marker="o",
    color="#0D9488",
    linewidth=2.5
)

for _, row in retention.iterrows():
    ax.annotate(
        f'{row["retention_pct"]:.2f}%',
        (
            row["day_number"],
            row["retention_pct"]
        ),
        xytext=(0, 10),
        textcoords="offset points",
        ha="center"
    )

ax.set_xticks(
    retention["day_number"]
)

ax.set_ylim(
    0,
    retention["retention_pct"].max() * 1.2
)

ax.set_title("Exact Day User Retention")
ax.set_xlabel("Days since first observed activity")
ax.set_ylabel("Retention, %")

save_chart(fig, "08_retention_curve.png")


# 3. Active users and stickiness

active = pd.read_csv(
    DATA / "active_users.csv",
    parse_dates=["metric_date"]
)

fig, axes = plt.subplots(
    2, 1,
    figsize=(12, 9),
    sharex=True
)

for metric, color in [
    ("dau", "#2563EB"),
    ("wau", "#0D9488"),
    ("mau", "#7C3AED")
]:
    axes[0].plot(
        active["metric_date"],
        active[metric],
        label=metric.upper(),
        color=color
    )

axes[0].set_title("Active User Dynamics")
axes[0].set_ylabel("Unique user IDs")
axes[0].legend()

axes[1].plot(
    active["metric_date"],
    active["dau_mau_pct"],
    color="#0D9488",
    label="DAU / MAU"
)

axes[1].plot(
    active["metric_date"],
    active["wau_mau_pct"],
    color="#2563EB",
    label="WAU / MAU"
)

axes[1].set_title("User Stickiness")
axes[1].set_ylabel("Percentage")
axes[1].legend()

fig.autofmt_xdate()

save_chart(fig, "09_active_users_stickiness.png")


print("\nRETENTION VISUALIZATION: SUCCESS")
