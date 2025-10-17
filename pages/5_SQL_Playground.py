import streamlit as st

from app.db import run_query_df
from app.query_library import load_named_queries
from app.styles import header

header("SQL Playground", "Run predefined queries and inspect results")

queries = load_named_queries("sql/queries.sql")

name = st.selectbox("Query", sorted(queries.keys())) if queries else None
if name:
    st.code(queries[name], language="sql")
    if st.button("Run", use_container_width=True):
        try:
            df = run_query_df(queries[name])
            st.dataframe(df, use_container_width=True, hide_index=True)
        except Exception as e:
            st.error(str(e))
