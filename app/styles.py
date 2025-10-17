import streamlit as st


def apply_page_config() -> None:
    st.set_page_config(
        page_title="Travel Planner",
        page_icon="🧭",
        layout="wide",
        initial_sidebar_state="expanded",
    )


def header(title: str, subtitle: str | None = None) -> None:
    st.markdown(
        f"""
        <div style='display:flex;align-items:center;gap:0.75rem;'>
            <span style='font-size:1.6rem'>🧭</span>
            <h2 style='margin:0'>{title}</h2>
        </div>
        {f"<p style='margin-top:-0.5rem;color:#9ca3af'>{subtitle}</p>" if subtitle else ''}
        <hr style='border-color:#374151;opacity:0.4;margin:0.5rem 0 1rem 0' />
        """,
        unsafe_allow_html=True,
    )


def metric_row(items: list[tuple[str, str, str]]) -> None:
    cols = st.columns(len(items))
    for col, (label, value, delta) in zip(cols, items):
        col.metric(label, value, delta)
