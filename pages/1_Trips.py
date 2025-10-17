import datetime as dt

import pandas as pd
import streamlit as st

from app.db import run_query_df, execute
from app.styles import header

header("Trips", "Create and manage trips")

# List trips
trip_list = run_query_df(
    "SELECT trip_id, trip_name, origin, destination, start_date, end_date, base_currency, budget_total FROM trips ORDER BY start_date DESC"
)
st.dataframe(trip_list, use_container_width=True, hide_index=True)

st.divider()

# Create trip form
with st.expander("➕ Add a new trip", expanded=False):
    with st.form("create_trip"):
        trip_name = st.text_input("Trip name", placeholder="Summer in Tokyo")
        description = st.text_area("Description", placeholder="Short description")
        col1, col2 = st.columns(2)
        with col1:
            origin = st.text_input("Origin", placeholder="SFO")
            start_date = st.date_input("Start date", value=dt.date.today())
            currency = st.selectbox("Base currency", ["USD", "EUR", "JPY", "INR", "GBP"], index=0)
        with col2:
            destination = st.text_input("Destination", placeholder="Tokyo")
            end_date = st.date_input("End date", value=dt.date.today() + dt.timedelta(days=7))
            budget = st.number_input("Budget total", min_value=0.0, step=100.0)
        submitted = st.form_submit_button("Create Trip", use_container_width=True)
        if submitted:
            execute(
                "INSERT INTO trips (trip_name, description, origin, destination, start_date, end_date, base_currency, budget_total)\n"
                "VALUES (:trip_name, :description, :origin, :destination, :start_date, :end_date, :base_currency, :budget_total)",
                {
                    "trip_name": trip_name,
                    "description": description,
                    "origin": origin,
                    "destination": destination,
                    "start_date": start_date,
                    "end_date": end_date,
                    "base_currency": currency,
                    "budget_total": budget,
                },
            )
            st.success("Trip created. Refresh the page to see it listed.")
