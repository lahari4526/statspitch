import sqlite3, time

conn = sqlite3.connect("statspitch.db")
cur = conn.cursor()

sql = open("week3_queries.sql").read()
queries = [q.strip() for q in sql.split(";") if q.strip()]

for q in queries:
    print("\n---")
    start = time.time()
    cur.execute(q)
    rows = cur.fetchall()
    print("Time ms:", round((time.time() - start) * 1000, 2))
    for row in rows[:15]:
        print(row)

conn.commit()
conn.close()
print("\nAll done")