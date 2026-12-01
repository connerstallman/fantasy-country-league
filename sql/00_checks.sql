-- 00_checks.sql
-- Row counts for every staging table, ran after each load.

SELECT 'men_results' AS tbl, COUNT(*) FROM stg_men_results
UNION ALL SELECT 'men_shootouts', COUNT(*) FROM stg_men_shootouts
UNION ALL SELECT 'women_results', COUNT(*) FROM stg_women_results
UNION ALL SELECT 'women_shootouts', COUNT(*) FROM stg_women_shootouts
UNION ALL SELECT 'medals', COUNT(*) FROM stg_medals
UNION ALL SELECT 'fifa_rank', COUNT(*) FROM stg_fifa_rank;