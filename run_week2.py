import sqlite3

conn = sqlite3.connect("statspitch.db")
cur = conn.cursor()
cur.execute("PRAGMA foreign_keys = ON")

with open("week2_queries.sql", encoding="utf-8") as f:
    queries = [q.strip() for q in f.read().split(";") if q.strip()]

for i, q in enumerate(queries, 1):
    print(f"\n--- Query {i} ---")
    for row in cur.execute(q):
        print(row)

print("\n--- Constraint tests ---")
try:
    cur.execute("INSERT INTO teams(team_name) VALUES ('Mumbai Indians')")
    print("UNIQUE test FAILED")
except sqlite3.IntegrityError as e:
    print("UNIQUE test passed:", e)

try:
    cur.execute("INSERT INTO deliveries(match_id, runs_batter) VALUES (99999999, 5)")
    print("FOREIGN KEY test FAILED")
except sqlite3.IntegrityError as e:
    print("FOREIGN KEY test passed:", e)

try:
    mid = cur.execute("SELECT match_id FROM matches LIMIT 1").fetchone()[0]
    cur.execute("INSERT INTO deliveries(match_id, runs_batter) VALUES (?, -5)", (mid,))
    print("CHECK test FAILED")
except sqlite3.IntegrityError as e:
    print("CHECK test passed:", e)

conn.rollback()
conn.close()
print("\nAll done")