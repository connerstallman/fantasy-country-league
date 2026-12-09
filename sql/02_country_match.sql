-- 02_country_match.sql
-- builds dim_country (195 countries) and maps every country spelling in the data to it

DROP TABLE IF EXISTS dim_country;
CREATE TABLE dim_country (
    country_id      INTEGER PRIMARY KEY,
    country_name    TEXT NOT NULL,
    iso3            CHAR(3) UNIQUE NOT NULL,
    continent       TEXT,
    league_region   TEXT
);

DROP TABLE IF EXISTS country_name_map;
CREATE TABLE country_name_map(
    source_name     TEXT PRIMARY KEY,
    country_id      INTEGER REFERENCES dim_country(country_id),
    match_type      TEXT
);

INSERT INTO country_name_map (source_name, country_id, match_type)
SELECT v.source_name, d.country_id, v.match_type
FROM (VALUES
    ('Congo', 'Republic of the Congo', 'spelling'),
    ('Republic of Ireland', 'Ireland', 'spelling'),
    ('São Tomé and Príncipe', 'Sao Tome and Principe', 'spelling'),
    ('Timor-Leste', 'East Timor', 'spelling'),
    ('England', 'United Kingdom', 'home nation'),
    ('Scotland', 'United Kingdom', 'home nation'),
    ('Wales', 'United Kingdom', 'home nation'),
    ('Northern Ireland', 'United Kingdom', 'home nation'),
    ('American Samoa', 'United States', 'territory'),
    ('Guam', 'United States', 'territory'),
    ('Northern Mariana Islands', 'United States', 'territory'),
    ('Puerto Rico', 'United States', 'territory'),
    ('United States Virgin Islands', 'United States', 'territory'),
    ('Anguilla', 'United Kingdom', 'territory'),
    ('Bermuda', 'United Kingdom', 'territory'),
    ('British Virgin Islands', 'United Kingdom', 'territory'),
    ('Cayman Islands', 'United Kingdom', 'territory'),
    ('Gibraltar', 'United Kingdom', 'territory'),
    ('Montserrat', 'United Kingdom', 'territory'),
    ('Turks and Caicos Islands', 'United Kingdom', 'territory'),
    ('French Guiana', 'France', 'territory'),
    ('Guadeloupe', 'France', 'territory'),
    ('Martinique', 'France', 'territory'),
    ('New Caledonia', 'France', 'territory'),
    ('Saint Martin', 'France', 'territory'),
    ('Tahiti', 'France', 'territory'),
    ('Aruba', 'Netherlands', 'territory'),
    ('Bonaire', 'Netherlands', 'territory'),
    ('Curaçao', 'Netherlands', 'territory'),
    ('Sint Maarten', 'Netherlands', 'territory'),
    ('Faroe Islands', 'Denmark', 'territory'),
    ('Greenland', 'Denmark', 'territory'),
    ('Hong Kong', 'China', 'territory'),
    ('Macau', 'China', 'territory'),
    ('Cook Islands', 'New Zealand', 'territory'),
    ('Kosovo', NULL, 'excluded'),
    ('Taiwan', NULL, 'excluded'),
    ('Basque Country', NULL, 'excluded'),
    ('Galicia', NULL, 'excluded'),
    ('Sápmi', NULL, 'excluded'),
    ('Székely Land', NULL, 'excluded'),
    ('Tamil Eelam', NULL, 'excluded')
) AS v(source_name, target_name, match_type)
LEFT JOIN dim_country d ON d.country_name = v.target_name;

WITH teams AS (
    SELECT home_team AS team FROM stg_men_results
    WHERE match_date BETWEEN '2024-01-01' AND '2024-12-31'
    UNION
    SELECT away_team FROM stg_men_results
    WHERE match_date BETWEEN '2024-01-01' AND '2024-12-31'
    UNION
    SELECT home_team FROM stg_women_results
    WHERE match_date BETWEEN '2024-01-01' AND '2024-12-31'
    UNION
    SELECT away_team FROM stg_women_results
    WHERE match_date BETWEEN '2024-01-01' AND '2024-12-31'
)
SELECT t.team
FROM teams t
LEFT JOIN dim_country d
    ON t.team = d.country_name
LEFT JOIN country_name_map m
    ON t.team = m.source_name
WHERE d.country_id IS NULL AND m.source_name IS NULL
ORDER BY t.team;