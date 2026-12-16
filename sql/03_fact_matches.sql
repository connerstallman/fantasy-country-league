-- 03_fact_matches.sql
-- clean table of all 2024 international matches (both men's and women's) with corresponding country_ids

DROP TABLE IF EXISTS fact_matches;
CREATE TABLE fact_matches AS

WITH matches AS (
    SELECT match_date, home_team, away_team, home_score, away_score, tournament, neutral, 'M' AS gender
    FROM stg_men_results
    WHERE match_date BETWEEN '2024-01-01' AND '2024-12-31'
    UNION ALL
    SELECT match_date, home_team, away_team, home_score, away_score, tournament, neutral, 'W' AS gender
    FROM stg_women_results
    WHERE match_date BETWEEN '2024-01-01' AND '2024-12-31'
),
shootouts AS (
    SELECT match_date, home_team, away_team, winner, 'M' AS gender
    FROM stg_men_shootouts
    UNION ALL
    SELECT match_date, home_team, away_team, winner, 'W' AS gender
    FROM stg_women_shootouts
)

SELECT ROW_NUMBER() OVER (ORDER BY mt.match_date, mt.gender, mt.home_team) AS match_id,
    mt.*,
    COALESCE(dh.country_id, mh.country_id) AS home_country_id,
    COALESCE(da.country_id, ma.country_id) AS away_country_id,
    so.winner AS shootout_winner,
    mt.tournament <> 'Friendly' AS is_tournament
FROM matches mt
    LEFT JOIN dim_country dh        ON mt.home_team = dh.country_name
    LEFT JOIN country_name_map mh   ON mt.home_team = mh.source_name
    LEFT JOIN dim_country da        ON mt.away_team = da.country_name
    LEFT JOIN country_name_map ma    ON mt.away_team = ma.source_name
    LEFT JOIN shootouts so
        ON mt.match_date = so.match_date
        AND mt.home_team = so.home_team
        AND mt.away_team = so.away_team
        AND mt.gender = so.gender;