import datetime as dt

import pandas as pd
import plotly.express as px
import streamlit as st

from app.db import run_query_df, execute
from app.styles import header

header("Itinerary", "Timeline of your trip segments")

trips = run_query_df("SELECT trip_id, trip_name FROM trips ORDER BY start_date DESC")
trip_map = {row.trip_name: row.trip_id for _, row in trips.iterrows()} if not trips.empty else {}
selected_trip_name = st.selectbox("Trip", list(trip_map.keys())) if trip_map else None
selected_trip_id = trip_map.get(selected_trip_name) if selected_trip_name else None

if selected_trip_id:
    df = run_query_df(
        "SELECT segment_id, segment_type, title, start_time, end_time, location_from, location_to, provider, confirmation_code, cost_amount, cost_currency\n"
        "FROM itinerary_segments WHERE trip_id = :trip_id ORDER BY start_time",
        {"trip_id": int(selected_trip_id)},
    )
    st.dataframe(df, use_container_width=True, hide_index=True)

    if not df.empty:
        # Timeline chart
        gdf = df.copy()
        gdf["end_time"] = gdf["end_time"].fillna(gdf["start_time"])  # guard
        fig = px.timeline(
            gdf,
            x_start="start_time",
            x_end="end_time",
            y="segment_type",
            color="segment_type",
            hover_name="title",
        )
        fig.update_yaxes(autorange="reversed")
        st.plotly_chart(fig, use_container_width=True)

st.divider()
with st.expander("➕ Add itinerary segment", expanded=False):
    with st.form("add_segment"):
        trip_for_form = st.selectbox("Trip", list(trip_map.keys()), key="trip_form") if trip_map else None
        seg_type = st.selectbox("Type", ["flight", "train", "bus", "car", "hotel", "activity", "other"])
        title = st.text_input("Title", placeholder="Flight to HND")
        c1, c2 = st.columns(2)
        with c1:
            start_dt = st.datetime_input("Start time", value=dt.datetime.now())
            loc_from = st.text_input("From", placeholder="SFO")
            provider = st.text_input("Provider", placeholder="United")
        with c2:
            end_dt = st.datetime_input("End time", value=dt.datetime.now() + dt.timedelta(hours=2))
            loc_to = st.text_input("To", placeholder="HND")
            conf = st.text_input("Confirmation", placeholder="ABC123")
        c3, c4 = st.columns(2)
        with c3:
            cost = st.number_input("Cost amount", min_value=0.0, step=10.0)
        with c4:
            currency = st.selectbox("Currency", ["USD", "EUR", "JPY", "INR", "GBP"], index=0)
        notes = st.text_area("Notes")
        submitted = st.form_submit_button("Add Segment", use_container_width=True)
        if submitted and trip_for_form:
            execute(
                "INSERT INTO itinerary_segments (trip_id, segment_type, title, start_time, end_time, location_from, location_to, provider, confirmation_code, cost_amount, cost_currency, notes)\n"
                "VALUES (:trip_id, :seg_type, :title, :start_time, :end_time, :from, :to, :provider, :conf, :cost, :currency, :notes)",
                {
                    "trip_id": int(trip_map[trip_for_form]),
                    "seg_type": seg_type,
                    "title": title,
                    "start_time": start_dt,
                    "end_time": end_dt,
                    "from": loc_from,
                    "to": loc_to,
                    "provider": provider,
                    "conf": conf,
                    "cost": cost,
                    "currency": currency,
                    "notes": notes,
                },
            )
            st.success("Segment added.")
