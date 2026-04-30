import sys
import psycopg2
import pandas as pd

# ─── CONFIG ───────────────────────────────────────────────────────────────────
DB_NAME = "jo538"
DB_USER = "jo538"
DB_HOST = "postgres.cs.rutgers.edu"
DB_PASS = "jo538"
# ──────────────────────────────────────────────────────────────────────────────

def main():
    if len(sys.argv) >= 2:
        query = sys.argv[1]
    else:
        query = sys.stdin.read().strip()

    query = query.strip()

    if not query.upper().startswith("SELECT"):
        print("Error: Only SELECT queries are accepted.")
        sys.exit(1)

    try:
        conn = psycopg2.connect(dbname=DB_NAME, user=DB_USER, host=DB_HOST, password=DB_PASS)
        df = pd.read_sql_query(query, conn)
        conn.close()

        if df.empty:
            print("Query returned no results.")
        else:
            pd.set_option("display.max_columns", None)
            pd.set_option("display.max_rows", None)
            pd.set_option("display.width", 200)
            pd.set_option("display.max_colwidth", 40)
            print(df.to_string(index=False))

    except Exception as e:
        print(f"Database error: {e}", file=sys.stderr)
        sys.exit(1)

if __name__ == "__main__":
    main()