import streamlit as st
import plotly.express as px
import pandas as pd

from app.db import run_query_df
from app.styles import header

header("Analytics", "Trends, categories, and budget vs actual")

trips = run_query_df("SELECT trip_id, trip_name FROM trips ORDER BY start_date DESC")
trip_map = {row.trip_name: row.trip_id for _, row in trips.iterrows()} if not trips.empty else {}
selected_trip_name = st.selectbox("Trip (optional)", ["All"] + list(trip_map.keys())) if trip_map else "All"
selected_trip_id = trip_map.get(selected_trip_name) if selected_trip_name != "All" else None

# Category breakdown
if selected_trip_id:
    cat = run_query_df(
        "SELECT category, SUM(amount) AS total FROM expenses WHERE trip_id = :tid GROUP BY category ORDER BY total DESC",
        {"tid": int(selected_trip_id)},
    )
else:
    cat = run_query_df("SELECT category, SUM(amount) AS total FROM expenses GROUP BY category ORDER BY total DESC")

if not cat.empty:
    fig = px.pie(cat, names="category", values="total", title="Expenses by Category")
    st.plotly_chart(fig, use_container_width=True)

# Spend over time
if selected_trip_id:
    over_time = run_query_df(
        "SELECT expense_date, SUM(amount) AS total FROM expenses WHERE trip_id = :tid GROUP BY expense_date ORDER BY expense_date",
        {"tid": int(selected_trip_id)},
    )
else:
    over_time = run_query_df("SELECT expense_date, SUM(amount) AS total FROM expenses GROUP BY expense_date ORDER BY expense_date")

if not over_time.empty:
    fig2 = px.line(over_time, x="expense_date", y="total", markers=True, title="Spend Over Time")
    st.plotly_chart(fig2, use_container_width=True)

# Budget vs actual by trip
bva = run_query_df("SELECT * FROM v_trip_expense_totals ORDER BY budget_remaining ASC")
if not bva.empty:
    fig3 = px.bar(bva, x="trip_name", y=["total_spent", "budget_total"], barmode="group", title="Budget vs Actual by Trip")
    st.plotly_chart(fig3, use_container_width=True)

# Paid by traveler
if selected_trip_id:
    paid_by = run_query_df(
        "SELECT tr.full_name, SUM(e.amount) AS paid FROM expenses e JOIN travelers tr ON tr.traveler_id = e.paid_by_id WHERE e.trip_id = :tid GROUP BY tr.full_name ORDER BY paid DESC",
        {"tid": int(selected_trip_id)},
    )
else:
    paid_by = run_query_df("SELECT tr.full_name, SUM(e.amount) AS paid FROM expenses e JOIN travelers tr ON tr.traveler_id = e.paid_by_id GROUP BY tr.full_name ORDER BY paid DESC")
if not paid_by.empty:
    fig4 = px.bar(paid_by, x="full_name", y="paid", title="Who Paid How Much")
    st.plotly_chart(fig4, use_container_width=True)
