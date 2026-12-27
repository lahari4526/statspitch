import csv, sqlite3

conn = sqlite3.connect("statspitch.db")
cur = conn.cursor()
cur.execute("PRAGMA foreign_keys = ON")

with open("IPL.csv", newline="", encoding="utf-8") as f:
    reader = csv.DictReader(f)
    rows = list(reader)
    cols = reader.fieldnames

cur.execute("DROP TABLE IF EXISTS staging_ipl")
cur.execute("CREATE TABLE staging_ipl (" + ",".join(f'"{c}" TEXT' for c in cols) + ")")
cur.executemany(
    "INSERT INTO staging_ipl VALUES (" + ",".join("?" * len(cols)) + ")",
    [[r[c] for c in cols] for r in rows]
)

cur.executescript("""
DROP TABLE IF EXISTS deliveries;
DROP TABLE IF EXISTS matches;
DROP TABLE IF EXISTS players;
DROP TABLE IF EXISTS teams;
CREATE TABLE teams (
    team_id INTEGER PRIMARY KEY,
    team_name TEXT NOT NULL UNIQUE
);
CREATE TABLE players (
    player_id INTEGER PRIMARY KEY,
    player_name TEXT NOT NULL UNIQUE
);
CREATE TABLE matches (
    match_id INTEGER PRIMARY KEY,
    match_date TEXT,
    venue TEXT,
    city TEXT,
    team1_id INTEGER REFERENCES teams(team_id),
    team2_id INTEGER REFERENCES teams(team_id),
    winner_id INTEGER REFERENCES teams(team_id)
);
CREATE TABLE deliveries (
    delivery_id INTEGER PRIMARY KEY,
    match_id INTEGER NOT NULL REFERENCES matches(match_id),
    innings INTEGER,
    over_no INTEGER,
    ball_no INTEGER,
    batting_team_id INTEGER REFERENCES teams(team_id),
    bowling_team_id INTEGER REFERENCES teams(team_id),
    batter_id INTEGER REFERENCES players(player_id),
    bowler_id INTEGER REFERENCES players(player_id),
    runs_batter INTEGER CHECK (runs_batter >= 0),
    runs_extras INTEGER CHECK (runs_extras >= 0),
    runs_total INTEGER CHECK (runs_total >= 0),
    is_wicket INTEGER CHECK (is_wicket IN (0,1))
);
""")

def team_id(name):
    if not name or name == "NA":
        return None
    cur.execute("INSERT OR IGNORE INTO teams(team_name) VALUES (?)", (name,))
    return cur.execute("SELECT team_id FROM teams WHERE team_name=?", (name,)).fetchone()[0]

def player_id(name):
    if not name or name == "NA":
        return None
    cur.execute("INSERT OR IGNORE INTO players(player_name) VALUES (?)", (name,))
    return cur.execute("SELECT player_id FROM players WHERE player_name=?", (name,)).fetchone()[0]

seen = set()
for r in rows:
    mid = int(r["match_id"])
    if mid not in seen:
        seen.add(mid)
        cur.execute(
            "INSERT OR IGNORE INTO matches VALUES (?,?,?,?,?,?,?)",
            (mid, r.get("date"), r.get("venue"), r.get("city"),
             team_id(r.get("batting_team")), team_id(r.get("bowling_team")), team_id(r.get("match_won_by")))
        )
    cur.execute(
        """INSERT INTO deliveries
        (match_id, innings, over_no, ball_no, batting_team_id, bowling_team_id,
         batter_id, bowler_id, runs_batter, runs_extras, runs_total, is_wicket)
        VALUES (?,?,?,?,?,?,?,?,?,?,?,?)""",
        (mid, r.get("innings"), r.get("over"), r.get("ball"),
         team_id(r.get("batting_team")), team_id(r.get("bowling_team")),
         player_id(r.get("batter")), player_id(r.get("bowler")),
         r.get("runs_batter") or 0, r.get("runs_extras") or 0,
         r.get("runs_total") or 0, 1 if r.get("bowler_wicket") in ("1", "True", "true") else 0)
    )

conn.commit()
for t in ["staging_ipl", "teams", "players", "matches", "deliveries"]:
    print(t, cur.execute(f"SELECT COUNT(*) FROM {t}").fetchone()[0])
conn.close()
print("Done")
