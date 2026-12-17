-- 04_rankings.sql
-- matches each team's FIFA rank (from the correct period) to every men's match

DROP TABLE IF EXISTS fifa_name_map;
CREATE TABLE fifa_name_map (
    results_name    TEXT PRIMARY KEY,
    fifa_name       TEXT NOT NULL
);

INSERT INTO fifa_name_map (results_name, fifa_name) VALUES
    ('Brunei', 'Brunei Darussalam'),
    ('Cape Verde', 'Cabo Verde'),
    ('China', 'China PR'),
    ('Czech Republic', 'Czechia'),
    ('DR Congo', 'Congo DR'),
    ('Gambia', 'The Gambia'),
    ('Hong Kong', 'Hong Kong, China'),
    ('Iran', 'IR Iran'),
    ('Ivory Coast', 'Côte d''Ivoire'),
    ('Kyrgyzstan', 'Kyrgyz Republic'),
    ('New Zealand', 'Aotearoa New Zealand'),
    ('North Korea', 'Korea DPR'),
    ('South Korea', 'Korea Republic'),
    ('Saint Kitts and Nevis', 'St Kitts and Nevis'),
    ('Saint Lucia', 'St Lucia'),
    ('Saint Vincent and the Grenadines', 'St Vincent and the Grenadines'),
    ('Turkey', 'Türkiye'),
    ('United States', 'USA'),
    ('United States Virgin Islands', 'US Virgin Islands'),
    ('Taiwan', 'Chinese Taipei')
;

DROP TABLE IF EXISTS match_ranks;
CREATE TABLE match_ranks AS
SELECT m.match_id,
    rh.rank AS home_rank,
    ra.rank AS away_rank
FROM fact_matches m
LEFT JOIN fifa_name_map fh ON m.home_team = fh.results_name
LEFT JOIN stg_fifa_rank rh
    ON rh.team = COALESCE(fh.fifa_name, m.home_team)
    AND rh.rank_year = CASE WHEN m.match_date < '2024-07-01' THEN 2023 ELSE 2024 END 
    AND rh.semester = CASE WHEN m.match_date < '2024-07-01' THEN 2 ELSE 1 END
LEFT JOIN fifa_name_map fa ON m.away_team = fa.results_name
LEFT JOIN stg_fifa_rank ra
    ON ra.team = COALESCE(fa.fifa_name, m.away_team)
    AND ra.rank_year = CASE WHEN m.match_date < '2024-07-01' THEN 2023 ELSE 2024 END 
    AND ra.semester = CASE WHEN m.match_date < '2024-07-01' THEN 2 ELSE 1 END
WHERE m.gender = 'M';

WITH teams AS (
    SELECT home_team AS team FROM fact_matches WHERE gender = 'M'
    UNION
    SELECT away_team AS team FROM fact_matches WHERE gender = 'M'
)
SELECT DISTINCT t.team
FROM teams t
LEFT JOIN fifa_name_map fm ON t.team = fm.results_name
LEFT JOIN stg_fifa_rank f
    ON COALESCE(fm.fifa_name, t.team) = f.team
    AND ((f.rank_year = 2023 AND f.semester = 2)
    OR  (f.rank_year = 2024 AND f.semester = 1))
WHERE f.team IS NULL
ORDER BY t.team;

SELECT COUNT(*) AS matches,
    COUNT(home_rank) AS with_home_rank,
    COUNT(away_rank) AS with_away_rank
FROM match_ranks;