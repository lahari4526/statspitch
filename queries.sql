-- 1. All players from CSK
SELECT * FROM players WHERE team_id = 1;

-- 2. All matches in Chennai
SELECT * FROM matches WHERE venue = 'Chennai';

-- 3. All bowlers
SELECT player_name, team_id FROM players WHERE role = 'Bowler';

-- 4. Top 5 oldest players
SELECT * FROM players ORDER BY age DESC LIMIT 5;

-- 5. Matches won by CSK
SELECT * FROM matches WHERE winner_team_id = 1;

-- 6. Count players in each team
SELECT team_id, COUNT(*) as total_players FROM players GROUP BY team_id;

-- 7. Number of matches per venue
SELECT venue, COUNT(*) as total_matches FROM matches GROUP BY venue;

-- 8. Oldest player age
SELECT MAX(age) as oldest_age FROM players;