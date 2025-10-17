Setup and Run Instructions

Prerequisites
- Python 3.10+
- Docker (optional, recommended)

Option A: Run MySQL via Docker (recommended)
1. Start database:
   ```bash
   docker compose up -d
   ```
   This loads `sql/schema.sql` and `sql/sample_data.sql` automatically.
2. Verify DB is healthy:
   ```bash
   docker compose ps
   ```

Option B: Use your own MySQL
1. Create DB and load schema + data:
   ```sql
   SOURCE sql/schema.sql;
   SOURCE sql/sample_data.sql;
   ```
2. Ensure credentials in `.env` match your setup.

Install Python deps
```bash
pip install -r requirements.txt
```

Run Streamlit app
```bash
streamlit run app/main.py
```

Navigation
- Overview: summary metrics
- Trips: create and list trips
- Itinerary: segments and timeline chart
- Expenses: add expenses, equal/custom splits, balances
- Analytics: pies/bars/lines (category, time, budget vs actual, who paid)
- SQL Playground: run named queries from `sql/queries.sql`

Notes
- Theme is configured in `.streamlit/config.toml`.
- Edit `.env` to point to a remote MySQL if needed.
- Schema includes helpful views `v_trip_expense_totals` and `v_traveler_balances`.
