-- 06_weekly_scores.sql
-- scores all Olympic medals, combines them with the previous soccer scores into one events table, and applies a best five events per week cap

DROP TABLE IF EXISTS fact_country_event;
CREATE TABLE fact_country_event AS
WITH medal_events AS (
SELECT COALESCE(d.country_id, m.country_id) AS country_id,
    s.medal_date AS event_date,
    CASE WHEN s.medal_type = 'Gold Medal'   THEN 5
         WHEN s.medal_type = 'Silver Medal' THEN 3
         WHEN s.medal_type = 'Bronze Medal' THEN 2
    END AS total_pts
FROM stg_medals s
LEFT JOIN dim_country d         ON s.country = d.country_name
LEFT JOIN country_name_map m    ON s.country = m.source_name
WHERE COALESCE(d.country_id, m.country_id) IS NOT NULL
),
all_events AS (
    SELECT country_id, match_date AS event_date, 'soccer' AS source, total_pts
    FROM match_points
    UNION ALL
    SELECT country_id, event_date, 'medal' AS source, total_pts
    FROM medal_events
)
SELECT country_id, event_date, source, total_pts,
    LEAST((event_date - DATE '2024-01-01') / 7 + 1, 52) AS week_num
FROM all_events;

DROP TABLE IF EXISTS fact_country_week;
CREATE TABLE fact_country_week AS
WITH ranked AS (
    SELECT country_id, week_num, total_pts,
        ROW_NUMBER() OVER (PARTITION BY country_id, week_num
                           ORDER BY total_pts DESC) AS event_rank
    FROM fact_country_event
)
SELECT country_id, week_num,
       COUNT(*)         AS events_counted,
       SUM(total_pts)   AS week_pts
FROM ranked
WHERE event_rank <= 5
GROUP BY country_id, week_num;

-- Check: medal counts by type (expect 329 Gold, 330 Silver, and 385 Bronze totaling 1,044 medals)

SELECT medal_type, COUNT(*) FROM stg_medals GROUP BY medal_type;

-- Check: Top 10 Countries from 2024 after applying best five events of the week cap

SELECT d.country_name
    SUM(w.week_pts) AS season_pts,
    SUM(w.events_counted) AS events_counted
FROM fact_country_week w
JOIN dim_country d ON w.country_id = d.country_id
GROUP BY d.country_name
ORDER BY season_pts DESC
LIMIT 10;