CREATE TABLE teams (
  team_id INTEGER PRIMARY KEY,
  team_name TEXT,
  city TEXT
);
CREATE TABLE players (
  player_id INTEGER PRIMARY KEY,
  player_name TEXT,
  team_id INTEGER,
  role TEXT,
  age INTEGER
);

CREATE TABLE matches (
  match_id INTEGER PRIMARY KEY,
  team1_id INTEGER,
  team2_id INTEGER,
  venue TEXT,
  match_date TEXT,
  winner_team_id INTEGER
);