-- 01_load.sql
-- Staging tables; one per raw CSV, loaded as is. Cleaning will occur in later steps.

DROP TABLE IF EXISTS stg_men_results;
CREATE TABLE stg_men_results (
    match_date  DATE,
    home_team   TEXT,
    away_team   TEXT,
    home_score  INTEGER,
    away_score  INTEGER,
    tournament  TEXT,
    city        TEXT,
    country     TEXT,
    neutral     BOOLEAN
);

DROP TABLE IF EXISTS stg_men_shootouts;
CREATE TABLE stg_men_shootouts (
    match_date      DATE,
    home_team       TEXT,
    away_team       TEXT,
    winner          TEXT,
    first_shooter   TEXT
);

DROP TABLE IF EXISTS stg_women_results;
CREATE TABLE stg_women_results (
    match_date  DATE,
    home_team   TEXT,
    away_team   TEXT,
    home_score  INTEGER,
    away_score  INTEGER,
    tournament  TEXT,
    city        TEXT,
    country     TEXT,
    neutral     BOOLEAN
);

DROP TABLE IF EXISTS stg_women_shootouts;
CREATE TABLE stg_women_shootouts (
    match_date      DATE,
    home_team       TEXT,
    away_team       TEXT,
    winner          TEXT,
    first_shooter   TEXT
);

DROP TABLE IF EXISTS stg_medals;
CREATE TABLE stg_medals (
    medal_type      TEXT,
    medal_code      TEXT,
    medal_date      DATE,
    name            TEXT,
    gender          TEXT,
    discipline      TEXT,
    event           TEXT,
    event_type      TEXT,
    url_event       TEXT,
    code            TEXT,
    country_code    TEXT,
    country         TEXT,
    country_long    TEXT
);

DROP TABLE IF EXISTS stg_fifa_rank;
CREATE TABLE stg_fifa_rank (
    rank_year       INTEGER,
    semester        INTEGER,
    rank            INTEGER,
    team            TEXT,
    acronym         TEXT,
    total_points    NUMERIC,
    previous_points NUMERIC,
    diff_points     NUMERIC
);