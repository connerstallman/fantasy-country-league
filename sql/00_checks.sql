-- 00_checks.sql
-- Row counts for every staging table, ran after each load.

SELECT 'men_results' AS tbl, COUNT(*) FROM stg_men_results
UNION ALL SELECT 'men_shootouts', COUNT(*) FROM stg_men_shootouts
UNION ALL SELECT 'women_results', COUNT(*) FROM stg_women_results
UNION ALL SELECT 'women_shootouts', COUNT(*) FROM stg_women_shootouts
UNION ALL SELECT 'medals', COUNT(*) FROM stg_medals
UNION ALL SELECT 'fifa_rank', COUNT(*) FROM stg_fifa_rank;

-- Countries per league region (expect 62, 54, 44, and 35 respectively)

SELECT league_region, COUNT(*)
FROM dim_country
GROUP BY league_region
ORDER BY COUNT(*) DESC;

-- Counts by type (expect spelling 4, home nation 4, territory 27, excluded 7)
SELECT match_type; COUNT(*) FROM country_name_map GROUP BY match_type;

-- Did any mapped rows fail to find its country? (expect 0 rows)
SELECT * FROM country_name_map
WHERE match_type <> 'excluded' AND country_id IS NULL;
