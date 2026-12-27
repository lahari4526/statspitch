-- JOIN 1: Top run scorers
SELECT p.player_name, SUM(d.runs_batter) AS total_runs
FROM deliveries d
JOIN players p ON p.player_id = d.batter_id
GROUP BY p.player_name
ORDER BY total_runs DESC
LIMIT 10;

-- JOIN 2: Top wicket takers
SELECT p.player_name, SUM(d.is_wicket) AS wickets
FROM deliveries d
JOIN players p ON p.player_id = d.bowler_id
GROUP BY p.player_name
ORDER BY wickets DESC
LIMIT 10;

-- JOIN 3: Matches with team names and winner
SELECT m.match_id, m.match_date, t1.team_name AS team1,
       t2.team_name AS team2, w.team_name AS winner, m.venue
FROM matches m
JOIN teams t1 ON t1.team_id = m.team1_id
JOIN teams t2 ON t2.team_id = m.team2_id
LEFT JOIN teams w ON w.team_id = m.winner_id
LIMIT 10;

-- JOIN 4: Runs scored by each batting team
SELECT t.team_name, SUM(d.runs_total) AS team_runs
FROM deliveries d
JOIN teams t ON t.team_id = d.batting_team_id
GROUP BY t.team_name
ORDER BY team_runs DESC;

-- GROUP BY + HAVING 1: Batters with more than 3000 runs
SELECT p.player_name, SUM(d.runs_batter) AS total_runs
FROM deliveries d
JOIN players p ON p.player_id = d.batter_id
GROUP BY p.player_name
HAVING total_runs > 3000
ORDER BY total_runs DESC;

-- GROUP BY + HAVING 2: Venues with more than 50 matches
SELECT venue, COUNT(*) AS matches_played
FROM matches
GROUP BY venue
HAVING matches_played > 50
ORDER BY matches_played DESC;

-- GROUP BY + HAVING 3: Bowlers with more than 100 wickets
SELECT p.player_name, SUM(d.is_wicket) AS wickets
FROM deliveries d
JOIN players p ON p.player_id = d.bowler_id
GROUP BY p.player_name
HAVING wickets > 100
ORDER BY wickets DESC;

-- GROUP BY: Wins per team
SELECT t.team_name, COUNT(*) AS wins
FROM matches m
JOIN teams t ON t.team_id = m.winner_id
GROUP BY t.team_name
ORDER BY wins DESC;