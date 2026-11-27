# user-behavior-analytics-sql

Behavioral feature engineering for user analytics, built with SQL, SQLite and Python.

This is the final project of an SQL course taught by [Téo Me Why](https://github.com/TeoMeWhy). It turns transactional data into user-level metrics of engagement: tables are built step by step, and time windows are used to measure how each user behaves over different periods. The resulting features are meant to be reused later in machine learning models.

## Goals

- Process transactional data with SQL
- Build behavioral features per user over time windows
- Produce engagement metrics ready for future machine learning work

## Stack

- **SQLite**: the database engine
- **Python 3.12**: runs the queries and builds the feature tables
- **pandas** and **SQLAlchemy**: query execution and data handling

## Project structure

```
.
├── data/              # SQLite database (not versioned)
├── sql/               # SQL queries
├── src/
│   └── db.py          # Connection and query helpers
├── requirements.txt
└── README.md
```

## Setup

1. Create and activate a virtual environment (Python 3.12, pinned in `.python-version`):

   ```bash
   python -m venv .venv
   source .venv/bin/activate
   ```

2. Install the dependencies:

   ```bash
   pip install -r requirements.txt
   ```

3. Place the course database at `data/database.db`. To use another location, set the `DB_PATH` environment variable.

4. Check the setup:

   ```bash
   python src/db.py
   ```

   It prints the SQLite version and the tables found in the database.

## Usage

Save queries in `sql/` and run them from Python:

```python
from src.db import read_query, run_query

df = run_query(read_query("my_query.sql"))
```

Queries can take named parameters, such as a reference date for a time window:

```python
run_query("SELECT * FROM my_table WHERE date < :ref_date", ref_date="2024-06-01")
```

## Credits

Course and project guidance by [Téo Me Why](https://github.com/TeoMeWhy).
