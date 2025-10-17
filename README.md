# Travel Itinerary and Expense Organizer

A MySQL + Streamlit app for managing trips, itineraries, and expenses with analytics.

## Quickstart

1. Create `.env` from `.env.example` and edit credentials.
2. Option A: Use your local MySQL and run the SQL in `sql/` to initialize.
3. Option B: Use Docker Compose (we include one) to spin up MySQL with sample data.
4. Install deps: `pip install -r requirements.txt`.
5. Run: `streamlit run app/main.py`.

## Folders
- `app/`: Python source code
- `pages/`: Streamlit multipage files
- `sql/`: Schema and sample data
- `.streamlit/`: Streamlit theme
