from pathlib import Path

import pandas as pd
import streamlit as st

from app.db import run_query_df
from app.styles import apply_page_config, header, metric_row

apply_page_config()

header("Travel Itinerary & Expense Organizer", "Overview and quick analytics")

left, right = st.columns([2, 1])

trips_df = run_query_df(
    "SELECT t.trip_id, t.trip_name, t.origin, t.destination, t.start_date, t.end_date, t.budget_total, IFNULL(SUM(e.amount),0) AS total_spent\n"
    "FROM trips t LEFT JOIN expenses e ON e.trip_id = t.trip_id\n"
    "GROUP BY t.trip_id, t.trip_name, t.origin, t.destination, t.start_date, t.end_date, t.budget_total\n"
    "ORDER BY t.start_date DESC"
)

with left:
    st.dataframe(
        trips_df,
        use_container_width=True,
        hide_index=True,
    )

with right:
    total_trips = len(trips_df)
    budget = trips_df["budget_total"].sum() if not trips_df.empty else 0
    spent = trips_df["total_spent"].sum() if not trips_df.empty else 0
    remaining = budget - spent
    metric_row(
        [
            ("Trips", f"{total_trips}", ""),
            ("Budget", f"${budget:,.0f}", ""),
            ("Spent", f"${spent:,.0f}", ""),
        ]
    )
    st.metric("Remaining", f"${remaining:,.0f}")

st.caption("Use the sidebar to navigate to Trips, Itinerary, Expenses, Analytics, and SQL Playground.")
