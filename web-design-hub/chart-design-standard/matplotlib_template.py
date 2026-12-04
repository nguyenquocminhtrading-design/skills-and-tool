"""Standard Matplotlib/Seaborn theme & helpers enforcing large data labels and clean layout."""

import matplotlib.pyplot as plt


def format_compact_number(value: float, is_percent: bool = False, decimals: int = 1) -> str:
    """Format numbers cleanly as K, M, B, or % for data labels."""
    if is_percent:
        return f"{value:.{decimals}f}%"
    abs_val = abs(value)
    if abs_val >= 1e9:
        return f"{value / 1e9:.{decimals}f}B"
    if abs_val >= 1e6:
        return f"{value / 1e6:.{decimals}f}M"
    if abs_val >= 1e3:
        return f"{value / 1e3:.{decimals}f}K"
    return f"{value:,.{decimals}f}" if decimals > 0 else f"{value:,.0f}"


def apply_standard_style(
    ax: plt.Axes,
    title: str,
    y_max: float | None = None,
    headroom: float = 0.18,
) -> plt.Axes:
    """Apply standard typography, horizontal-only gridlines, and Y-axis headroom."""
    ax.set_title(title, fontsize=20, fontweight="bold", pad=16, loc="left")
    ax.tick_params(axis="both", labelsize=13)
    ax.yaxis.grid(True, color="#E0E0E0", linestyle="-", linewidth=0.8)
    ax.xaxis.grid(False)
    ax.set_axisbelow(True)

    for spine in ("top", "right"):
        ax.spines[spine].set_visible(False)

    if y_max is not None and y_max > 0:
        ax.set_ylim(0, y_max * (1 + headroom))
    return ax


def add_bar_labels(
    ax: plt.Axes,
    bars,
    is_percent: bool = False,
    decimals: int = 1,
    fontsize: int = 15,
) -> None:
    """Attach large, bold data labels above bars."""
    for bar in bars:
        height = bar.get_height()
        label = format_compact_number(height, is_percent=is_percent, decimals=decimals)
        ax.annotate(
            label,
            xy=(bar.get_x() + bar.get_width() / 2, height),
            xytext=(0, 6),
            textcoords="offset points",
            ha="center",
            va="bottom",
            fontsize=fontsize,
            fontweight="bold",
        )


def save_chart_hd(fig: plt.Figure, output_path: str, dpi: int = 300) -> None:
    """Export Matplotlib figure at 300 DPI."""
    fig.savefig(output_path, dpi=dpi, bbox_inches="tight", facecolor="#FFFFFF")
