-- 02_country_match.sql
-- builds dim_country (195 countries) and maps every country spelling in the data to it

DROP TABLE IF EXISTS country_name_map;
DROP TABLE IF EXISTS dim_country;
CREATE TABLE dim_country (
    country_id      INTEGER PRIMARY KEY,
    country_name    TEXT NOT NULL,
    iso3            CHAR(3) UNIQUE NOT NULL,
    continent       TEXT,
    league_region   TEXT
);
CREATE TABLE country_name_map(
    source_name     TEXT PRIMARY KEY,
    country_id      INTEGER REFERENCES dim_country(country_id),
    match_type      TEXT
);

-- Load data/reference/dim_country.csv into dim_country with pgAdmin Import/Export (header on, comma delimiter)
-- Do that step before running the inserts to ensure that each insert correctly maps spellings to countries

-- Soccer results (both men's and women's 2024)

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

-- Olympic medals (Paris 2024)

INSERT INTO country_name_map (source_name, country_id, match_type)
SELECT v.source_name, d.country_id, v.match_type
FROM (VALUES
    ('Cabo Verde', 'Cape Verde', 'spelling'),
    ('Côte d''Ivoire', 'Ivory Coast', 'spelling'),
    ('Czechia', 'Czech Republic', 'spelling'),
    ('DPR Korea', 'North Korea', 'spelling'),
    ('IR Iran', 'Iran', 'spelling'),
    ('Korea', 'South Korea', 'spelling'),
    ('Republic of Moldova', 'Moldova', 'spelling'),
    ('Türkiye', 'Turkey', 'spelling'),
    ('Great Britain', 'United Kingdom', 'spelling'),
    ('Hong Kong, China', 'China', 'territory'),
    ('Chinese Taipei', NULL, 'excluded'),
    ('AIN', NULL, 'excluded'),
    ('EOR', NULL, 'excluded')
) AS v(source_name, target_name, match_type)
LEFT JOIN dim_country d ON d.country_name = v.target_name;

-- FIFA rankings (2023 semester 2 + 2024 semester 1)

INSERT INTO country_name_map (source_name, country_id, match_type)
SELECT v.source_name, d.country_id, v.match_type
FROM (VALUES
    ('Aotearoa New Zealand', 'New Zealand', 'spelling'),
    ('Brunei Darussalam', 'Brunei', 'spelling'),
    ('China PR', 'China', 'spelling'),
    ('Congo DR', 'DR Congo', 'spelling'),
    ('Korea DPR', 'North Korea', 'spelling'),
    ('Korea Republic', 'South Korea', 'spelling'),
    ('Kyrgyz Republic', 'Kyrgyzstan', 'spelling'),
    ('St Kitts and Nevis', 'Saint Kitts and Nevis', 'spelling'),
    ('St Lucia', 'Saint Lucia', 'spelling'),
    ('St Vincent and the Grenadines', 'Saint Vincent and the Grenadines', 'spelling'),
    ('The Gambia', 'Gambia', 'spelling'),
    ('USA', 'United States', 'spelling'),
    ('US Virgin Islands', 'United States', 'territory')
) AS v(source_name, target_name, match_type)
LEFT JOIN dim_country d ON d.country_name = v.target_name;

-- Final checks: each should return 0 rows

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

-- Olympic medals via unmatched countries

SELECT DISTINCT s.country
FROM stg_medals s
LEFT JOIN dim_country d
    ON s.country = d.country_name
LEFT JOIN country_name_map m
    ON s.country = m.source_name
WHERE d.country_id IS NULL AND m.source_name IS NULL
ORDER BY s.country;

-- FIFA rankings via unmatched countries

SELECT DISTINCT f.team
FROM stg_fifa_rank f
LEFT JOIN dim_country d
    ON f.team = d.country_name
LEFT JOIN country_name_map m
    ON f.team = m.source_name
WHERE ((f.rank_year = 2023 AND f.semester = 2)
    OR (f.rank_year = 2024 AND f.semester = 1))
AND d.country_id IS NULL
AND m.source_name IS NULL
ORDER BY f.team;