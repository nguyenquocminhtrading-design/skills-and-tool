"""Standard Plotly theme & helpers enforcing large data labels and clean layout."""

import plotly.graph_objects as go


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


def apply_standard_layout(
    fig: go.Figure,
    title: str,
    y_max: float | None = None,
    headroom: float = 0.18,
    height: int = 600,
    width: int = 1000,
) -> go.Figure:
    """Apply standard typography, horizontal-only gridlines, and Y-axis headroom."""
    yaxis_cfg: dict = {
        "showgrid": True,
        "gridcolor": "#E0E0E0",
        "gridwidth": 1,
        "tickfont": {"size": 13},
        "zeroline": True,
        "zerolinecolor": "#BDBDBD",
    }
    if y_max is not None and y_max > 0:
        yaxis_cfg["range"] = [0, y_max * (1 + headroom)]

    fig.update_layout(
        title={"text": f"<b>{title}</b>", "font": {"size": 20}},
        plot_bgcolor="#FFFFFF",
        paper_bgcolor="#FFFFFF",
        width=width,
        height=height,
        margin={"t": 80, "r": 40, "b": 60, "l": 60},
        xaxis={
            "showgrid": False,
            "tickfont": {"size": 13},
        },
        yaxis=yaxis_cfg,
        legend={"font": {"size": 13}},
    )
    return fig


def save_chart_hd(fig: go.Figure, output_path: str, scale: float = 3.0) -> None:
    """Export Plotly figure at Ultra-HD resolution (300 DPI equivalent)."""
    fig.write_image(output_path, scale=scale)
