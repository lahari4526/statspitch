# StatsPitch Week 2

IPL data ni CSV nunchi SQLite database loki load chesam.

## Tables
- staging_ipl: 295732 rows, raw CSV data
- teams: 19 rows
- players: 806 rows
- matches: 1243 rows
- deliveries: 295732 rows

## Constraints
- PRIMARY KEY: prathi table ki unique id
- FOREIGN KEY: deliveries.match_id, batter_id, bowler_id, batting_team_id
- UNIQUE: teams.team_name, players.player_name
- CHECK: runs_batter >= 0, is_wicket IN (0, 1)
- NOT NULL: team_name, player_name

## Files
- load_data.py: IPL.csv ni statspitch.db loki load chestundi
- week2_queries.sql: 4 JOIN queries, 3 GROUP BY + HAVING queries
- run_week2.py: queries run chesi constraint tests chestundi
- week2_output.txt: queries output

## How to run
py load_data.py
py run_week2.py

## Constraint test results
- UNIQUE test passed
- FOREIGN KEY test passed
- CHECK test passed