import datetime as dt
from typing import List

import pandas as pd
import plotly.express as px
import streamlit as st

from app.db import run_query_df, execute
from app.styles import header

header("Expenses", "Record purchases and split with travelers")

trips = run_query_df("SELECT trip_id, trip_name FROM trips ORDER BY start_date DESC")
trip_map = {row.trip_name: row.trip_id for _, row in trips.iterrows()} if not trips.empty else {}
selected_trip_name = st.selectbox("Trip", list(trip_map.keys())) if trip_map else None
selected_trip_id = trip_map.get(selected_trip_name) if selected_trip_name else None

if selected_trip_id:
    # Members
    members = run_query_df(
        "SELECT tm.traveler_id, tr.full_name FROM trip_members tm JOIN travelers tr ON tr.traveler_id = tm.traveler_id WHERE tm.trip_id = :tid ORDER BY tr.full_name",
        {"tid": int(selected_trip_id)},
    )
    member_map = {row.full_name: int(row.traveler_id) for _, row in members.iterrows()}

    # Expenses table
    exp_df = run_query_df(
        "SELECT e.expense_id, e.expense_date, e.category, e.amount, e.currency, tr.full_name AS paid_by, e.merchant\n"
        "FROM expenses e JOIN travelers tr ON tr.traveler_id = e.paid_by_id\n"
        "WHERE e.trip_id = :tid ORDER BY e.expense_date DESC, e.expense_id DESC",
        {"tid": int(selected_trip_id)},
    )
    st.dataframe(exp_df, use_container_width=True, hide_index=True)

    st.divider()
    with st.expander("➕ Add an expense", expanded=False):
        with st.form("add_expense"):
            c1, c2 = st.columns(2)
            with c1:
                category = st.selectbox("Category", ["transport","lodging","food","activities","shopping","fees","misc"], index=2)
                amount = st.number_input("Amount", min_value=0.0, step=1.0)
                currency = st.selectbox("Currency", ["USD","EUR","JPY","INR","GBP"], index=0)
                date = st.date_input("Date", value=dt.date.today())
            with c2:
                paid_by = st.selectbox("Paid by", list(member_map.keys()))
                merchant = st.text_input("Merchant", placeholder="Store / Vendor")
                method = st.selectbox("Payment method", ["cash","card","transfer","wallet"], index=1)
            seg = run_query_df(
                "SELECT segment_id, title FROM itinerary_segments WHERE trip_id = :tid ORDER BY start_time",
                {"tid": int(selected_trip_id)},
            )
            seg_map = {row.title: int(row.segment_id) for _, row in seg.iterrows()} if not seg.empty else {}
            segment_title = st.selectbox("Linked segment (optional)", ["-"] + list(seg_map.keys()))

            st.markdown("#### Split")
            split_mode = st.radio("Mode", ["Equal", "Custom"], horizontal=True)
            custom_shares = {}
            if split_mode == "Custom":
                for name in member_map.keys():
                    custom_shares[name] = st.number_input(f"{name}", min_value=0.0, value=0.0, step=1.0, key=f"share_{name}")

            submitted = st.form_submit_button("Add Expense", use_container_width=True)
            if submitted:
                paid_by_id = member_map[paid_by]
                segment_id = seg_map.get(segment_title) if segment_title and segment_title != "-" else None
                execute(
                    "INSERT INTO expenses (trip_id, segment_id, category, amount, currency, expense_date, paid_by_id, merchant, payment_method)\n"
                    "VALUES (:trip_id, :segment_id, :category, :amount, :currency, :date, :paid_by, :merchant, :method)",
                    {
                        "trip_id": int(selected_trip_id),
                        "segment_id": segment_id,
                        "category": category,
                        "amount": amount,
                        "currency": currency,
                        "date": date,
                        "paid_by": paid_by_id,
                        "merchant": merchant,
                        "method": method,
                    },
                )
                # Get last expense id
                last = run_query_df("SELECT LAST_INSERT_ID() AS id")
                expense_id = int(last.iloc[0]["id"]) if not last.empty else None
                if expense_id:
                    if split_mode == "Equal":
                        share = amount / max(len(member_map), 1)
                        for tid in member_map.values():
                            execute(
                                "INSERT INTO expense_splits (expense_id, traveler_id, share_amount) VALUES (:eid, :tid, :share)",
                                {"eid": expense_id, "tid": int(tid), "share": float(share)},
                            )
                    else:
                        total_custom = sum(custom_shares.values()) if custom_shares else 0
                        if total_custom <= 0:
                            st.error("Custom shares must sum to > 0")
                        else:
                            for name, share_val in custom_shares.items():
                                execute(
                                    "INSERT INTO expense_splits (expense_id, traveler_id, share_amount) VALUES (:eid, :tid, :share)",
                                    {"eid": expense_id, "tid": int(member_map[name]), "share": float(share_val)},
                                )
                st.success("Expense added.")

    st.divider()
    st.subheader("Balances")
    bal = run_query_df(
        "SELECT * FROM v_traveler_balances WHERE trip_id = :tid ORDER BY full_name",
        {"tid": int(selected_trip_id)},
    )
    st.dataframe(bal, use_container_width=True, hide_index=True)

