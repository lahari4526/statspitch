-- Q1: Strike rate using CTE
WITH batting AS (
    SELECT batter_id,
           SUM(runs_batter) AS runs,
           COUNT(*) AS balls
    FROM deliveries
    GROUP BY batter_id
)
SELECT p.player_name, b.runs, b.balls,
       ROUND(b.runs * 100.0 / NULLIF(b.balls, 0), 2) AS strike_rate
FROM batting b
JOIN players p ON p.player_id = b.batter_id
ORDER BY strike_rate DESC
LIMIT 10;


-- Q2: Economy rate
SELECT p.player_name,
       COUNT(*) AS balls,
       SUM(d.runs_total) AS runs_given,
       ROUND(SUM(d.runs_total) * 6.0 / NULLIF(COUNT(*), 0), 2) AS economy
FROM deliveries d
JOIN players p ON p.player_id = d.bowler_id
GROUP BY d.bowler_id
HAVING COUNT(*) >= 60
ORDER BY economy ASC
LIMIT 10;


-- Q3: Above average strike rate
WITH batting AS (
    SELECT batter_id,
           SUM(runs_batter) AS runs,
           COUNT(*) AS balls,
           SUM(runs_batter) * 100.0 / NULLIF(COUNT(*), 0) AS strike_rate
    FROM deliveries
    GROUP BY batter_id
    HAVING COUNT(*) >= 100
)
SELECT p.player_name, b.runs, b.balls,
       ROUND(b.strike_rate, 2) AS strike_rate
FROM batting b
JOIN players p ON p.player_id = b.batter_id
WHERE b.strike_rate > (SELECT AVG(strike_rate) FROM batting)
ORDER BY b.strike_rate DESC;


-- Q4: Views
CREATE VIEW IF NOT EXISTS batting_summary AS
SELECT p.player_name,
       SUM(d.runs_batter) AS runs,
       COUNT(*) AS balls,
       ROUND(SUM(d.runs_batter) * 100.0 / NULLIF(COUNT(*), 0), 2) AS strike_rate
FROM deliveries d
JOIN players p ON p.player_id = d.batter_id
GROUP BY d.batter_id;


CREATE VIEW IF NOT EXISTS bowling_summary AS
SELECT p.player_name,
       COUNT(*) AS balls,
       SUM(d.runs_total) AS runs_given,
       ROUND(SUM(d.runs_total) * 6.0 / NULLIF(COUNT(*), 0), 2) AS economy
FROM deliveries d
JOIN players p ON p.player_id = d.bowler_id
GROUP BY d.bowler_id;


-- Q5: Index
EXPLAIN QUERY PLAN
SELECT * FROM deliveries WHERE match_id = 1;

CREATE INDEX IF NOT EXISTS idx_deliveries_match_id
ON deliveries(match_id);

EXPLAIN QUERY PLAN
SELECT * FROM deliveries WHERE match_id = 1;