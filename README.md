# user-behavior-analytics-sql

Behavioral feature engineering for user analytics, built with SQL, SQLite and Python.

This is the final project of an SQL course taught by [Téo Me Why](https://github.com/TeoMeWhy). It turns transactional data into user-level metrics of engagement: tables are built step by step, and time windows are used to measure how each user behaves over different periods. The resulting features are meant to be reused later in machine learning models.

## Goals

- Process transactional data with SQL
- Build behavioral features per user over time windows
- Produce engagement metrics ready for future machine learning work

### User behavior profile

The final output is a table with one row per user and these features:

1. Number of transactions: lifetime, D7, D14, D28 and D56
2. Days since the last transaction
3. Account age (days since the user joined)
4. Most used product: lifetime, D7, D14, D28 and D56
5. Current points balance
6. Points earned: lifetime, D7, D14, D28 and D56
7. Points spent: lifetime, D7, D14, D28 and D56
8. Most active days of the week (D28)
9. Most active time of day (D28)
10. Engagement in D28 compared with lifetime

Dn means the last n days. For example, D7 covers the last 7 days.

## Stack

- **SQLite**: the database engine
- **Python 3.12**: runs the queries and builds the feature tables
- **pandas** and **SQLAlchemy**: query execution and data handling

## Project structure

```
.
├── etl_project.sql    # Query that builds the user behavior profile
├── etl.py             # Runs the query and saves the result (to be added)
├── requirements.txt
└── README.md
```

The data stays local and is not versioned (see `.gitignore`):

```
├── database.db              # SQLite database
├── clients.csv
├── products.csv
├── transactions.csv
└── transaction_product.csv
```

## Data

The database has four tables. Table and column names were translated from Portuguese to English.

| Table | Description |
|---|---|
| `clients` | One row per user: social media flags, points balance, creation and update dates |
| `products` | Products and actions that earn or spend points |
| `transactions` | Point transactions per user |
| `transaction_product` | Products included in each transaction |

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

3. Place the course database at the project root as `database.db`.

## Usage

Run the query directly with SQLite:

```bash
sqlite3 -header -column database.db < etl_project.sql
```

## Credits

Course and project guidance by [Téo Me Why](https://github.com/TeoMeWhy).
