import sqlite3

con = sqlite3.connect("statspitch.db")
cur = con.cursor()

for f in ["schema.sql", "seed.sql"]:
    cur.executescript(open(f).read())

print("Database ready!")

for line in open("queries.sql"):
    line = line.strip()
    if line.startswith("SELECT"):
        print("\nQuery:", line)
        for row in cur.execute(line):
            print(row)

con.commit()
con.close()