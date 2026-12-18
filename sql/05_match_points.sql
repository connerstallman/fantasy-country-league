-- 05_match_points.sql
-- splits each soccer match into one row per team and scores it: wins/draws/losses, shootouts, includes tournament multipliers and upset bonuses

DROP TABLE IF EXISTS match_points;
CREATE TABLE match_points AS

WITH team_rows as (
    SELECT m.match_id, m.match_date, m.gender, m.is_tournament, m.shootout_winner,
        m.home_team         AS team,
        m.home_country_id   AS country_id,
        m.home_score        AS goals_for,
        m.away_score        AS goals_against,
        r.home_rank         AS team_rank,
        r.away_rank         AS opp_rank
    FROM fact_matches m
    LEFT JOIN match_ranks r ON m.match_id = r.match_id
    UNION ALL
    SELECT m.match_id, m.match_date, m.gender, m.is_tournament, m.shootout_winner,
        m.away_team         AS team,
        m.away_country_id   AS country_id,
        m.away_score        AS goals_for,
        m.home_score        AS goals_against,
        r.away_rank         AS team_rank,
        r.home_rank         AS opp_rank
    FROM fact_matches m
    LEFT JOIN match_ranks r ON m.match_id = r.match_id
),
scored AS (
SELECT match_id, match_date, gender, team, country_id,
    goals_for, goals_against,
    CASE WHEN goals_for > goals_against THEN 'W'
         WHEN goals_for < goals_against THEN 'L'
    ELSE 'D' END AS result,

    CASE WHEN goals_for > goals_against THEN 3
         WHEN goals_for < goals_against THEN 0
         WHEN shootout_winner = team    THEN 2
    ELSE 1
END as base_pts,

    CASE WHEN is_tournament             THEN 1.5
    ELSE 1.0
END AS multiplier,

    CASE WHEN goals_for > goals_against AND team_rank > opp_rank
         THEN (team_rank - opp_rank) / 10
         ELSE 0
END AS upset_bonus
FROM team_rows
WHERE country_id IS NOT NULL
)
SELECT *,
    base_pts * multiplier + upset_bonus AS total_pts
FROM scored;

-- Check: top 10 countries by soccer points in 2024 (before we establish the weekly cap)

SELECT d.country_name, SUM(p.total_pts) AS soccer_pts, COUNT(*) AS matches
FROM match_points p
JOIN dim_country d ON p.country_id = d.country_id
GROUP BY d.country_name
ORDER BY soccer_pts DESC
LIMIT 10;
