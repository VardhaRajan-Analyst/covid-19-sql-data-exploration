/* ============================================================
   COVID-19 DATA EXPLORATION — SQL PORTFOLIO PROJECT
   ============================================================
   Data source : Our World in Data (OWID) COVID dataset
   Tables      : CovidDeaths, CovidVaccinations
   Period      : Jan 2020 - Apr 2021
   Tool        : MySQL 8.0

   This project explores global COVID-19 case, death, testing,
   vaccination, hospital-strain, and demographic data using SQL:
   joins, aggregate functions, CTEs, window functions, and a
   stored procedure.
   ============================================================ */


-- ------------------------------------------------------------
-- 0. SETUP: create database & load raw data
-- ------------------------------------------------------------

-- Check where MySQL allows file imports from (LOAD DATA INFILE
-- only works from this directory for security reasons)
SHOW VARIABLES LIKE "secure_file_priv";

CREATE DATABASE covid_project;
USE covid_project;

SHOW TABLES;

-- Clear tables before reloading, so re-running this script is safe
TRUNCATE TABLE coviddeaths;
TRUNCATE TABLE covidvaccinations;

LOAD DATA INFILE "C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/covidvaccinations1.csv"
INTO TABLE covidvaccinations
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES;

LOAD DATA INFILE "C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/Coviddeaths1.csv"
INTO TABLE coviddeaths
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES;

SELECT * FROM covidvaccinations;
SELECT * FROM coviddeaths;


-- ------------------------------------------------------------
-- 1. INITIAL EXPLORATION
-- ------------------------------------------------------------

SELECT continent, location, date, total_cases, new_cases
FROM coviddeaths;


-- ------------------------------------------------------------
-- 2. TOTAL CASES BY COUNTRY
-- ------------------------------------------------------------
-- `continent IS NOT NULL` filters out aggregate rows
-- (e.g. "World", "Europe", "Asia") so we only see real countries.

SELECT location, MAX(total_cases) AS total_cases, SUM(new_cases) AS cases_sum_check
FROM coviddeaths
WHERE continent IS NOT NULL
GROUP BY location
ORDER BY 2 DESC;

-- Flip the filter: look only at the continent/region aggregate rows
SELECT location, MAX(total_cases) AS total_cases, SUM(new_cases) AS cases_sum_check
FROM coviddeaths
WHERE continent IS NULL
GROUP BY location
ORDER BY 2 DESC;


-- ------------------------------------------------------------
-- 3. TOTAL DEATHS BY COUNTRY
-- ------------------------------------------------------------

SELECT continent, location, date, total_deaths, new_deaths
FROM coviddeaths;

SELECT location, MAX(total_deaths) AS total_deaths, SUM(new_deaths) AS deaths_sum_check
FROM coviddeaths
WHERE continent IS NOT NULL
GROUP BY location
ORDER BY 2 DESC;

-- Fix column types: CSV import can bring numeric columns in as text
-- when they contain blanks/NULLs, so force them to DOUBLE for math.
ALTER TABLE coviddeaths
    MODIFY COLUMN total_deaths DOUBLE,
    MODIFY COLUMN new_deaths DOUBLE;

SELECT location, MAX(total_deaths) AS total_deaths, SUM(new_deaths) AS deaths_sum_check
FROM coviddeaths
WHERE continent IS NULL
GROUP BY location
ORDER BY 2 DESC;


-- ------------------------------------------------------------
-- 4. MONTH-OVER-MONTH CASE GROWTH (CTE + window function)
-- ------------------------------------------------------------
-- Two chained CTEs: first aggregate cases by year/month for a
-- given country, then use LAG() to compare each month to the
-- previous one and compute a % change.
--
-- NOTE: LAG() must be ordered by time (t_year, t_month) or it
-- will grab an arbitrary "previous" row instead of the prior
-- month. This is corrected below vs. the original draft.

WITH monthly_cases AS (
    SELECT
        YEAR(date)  AS t_year,
        MONTH(date) AS t_month,
        SUM(new_cases) AS total_cases
    FROM coviddeaths
    WHERE continent IS NOT NULL
      AND location = 'China'          -- example country; swap or parameterize
    GROUP BY YEAR(date), MONTH(date)
    ORDER BY 1, 2
),
previous_cases_diff AS (
    SELECT *,
        LAG(total_cases) OVER (ORDER BY t_year, t_month) AS previous_cases,
        total_cases - LAG(total_cases) OVER (ORDER BY t_year, t_month) AS cases_diff
    FROM monthly_cases
)
SELECT *,
    ROUND(cases_diff * 100 / previous_cases, 2) AS percentage_change
FROM previous_cases_diff;


-- ------------------------------------------------------------
-- 5. REUSABLE STORED PROCEDURE VERSION
-- ------------------------------------------------------------
-- Same logic as above, wrapped in a procedure so it can be run
-- for any country without rewriting the query.

DELIMITER $$

CREATE PROCEDURE monthly_cases_change_inlocation(IN loc TEXT)
BEGIN
    WITH monthly_cases AS (
        SELECT
            YEAR(date)  AS t_year,
            MONTH(date) AS t_month,
            SUM(new_cases) AS total_cases
        FROM coviddeaths
        WHERE continent IS NOT NULL
          AND location = loc
        GROUP BY YEAR(date), MONTH(date)
        ORDER BY 1, 2
    ),
    previous_cases_diff AS (
        SELECT *,
            LAG(total_cases) OVER (ORDER BY t_year, t_month) AS previous_cases,
            total_cases - LAG(total_cases) OVER (ORDER BY t_year, t_month) AS cases_diff
        FROM monthly_cases
    )
    SELECT *,
        ROUND(cases_diff * 100 / previous_cases, 2) AS percentage_change
    FROM previous_cases_diff;
END$$

DELIMITER ;

CALL monthly_cases_change_inlocation('China');


-- ------------------------------------------------------------
-- 6. INFECTION & DEATH RATE AS % OF POPULATION
-- ------------------------------------------------------------
-- Normalizing by population so small and large countries can be
-- fairly compared (a country with more raw cases isn't
-- necessarily more "infected" per capita).

SELECT continent, location, date, population, total_cases, new_cases, total_deaths, new_deaths
FROM coviddeaths;

SELECT
    location,
    population,
    ROUND(MAX(total_cases) * 100 / population, 4) AS pct_population_infected,
    ROUND(SUM(new_cases)   * 100 / population, 4) AS pct_population_infected_check
FROM coviddeaths
WHERE continent IS NOT NULL
GROUP BY location, population
ORDER BY 3 DESC;

SELECT
    location,
    population,
    ROUND(MAX(total_deaths) * 100 / population, 4) AS pct_population_died,
    ROUND(SUM(new_deaths)   * 100 / population, 4) AS pct_population_died_check
FROM coviddeaths
WHERE continent IS NOT NULL
GROUP BY location, population
ORDER BY 3 DESC;


-- ------------------------------------------------------------
-- 7. VACCINATION DATA: CLEAN & AGGREGATE
-- ------------------------------------------------------------

SELECT * FROM covidvaccinations WHERE location = 'India';

ALTER TABLE covidvaccinations
    MODIFY COLUMN total_vaccinations DOUBLE,
    MODIFY COLUMN new_vaccinations DOUBLE;

SELECT location, MAX(total_vaccinations) AS total_vaccinations, SUM(new_vaccinations) AS vaccinations_sum_check
FROM covidvaccinations
WHERE continent IS NOT NULL
GROUP BY location
ORDER BY 2 DESC;


-- ------------------------------------------------------------
-- 8. JOIN DEATHS + VACCINATIONS: VACCINATION COVERAGE
-- ------------------------------------------------------------
-- Standard join key for this dataset: location + date.

SELECT
    cd.location,
    cd.population,
    ROUND(MAX(cv.total_vaccinations) * 100 / cd.population, 4) AS pct_population_vaccinated,
    ROUND(SUM(cv.new_vaccinations)   * 100 / cd.population, 4) AS pct_population_vaccinated_check
FROM coviddeaths AS cd
JOIN covidvaccinations AS cv
    ON cd.location = cv.location AND cd.date = cv.date
WHERE cd.continent IS NOT NULL
GROUP BY cd.location, cd.population
ORDER BY 3 DESC;

-- Full joined preview
SELECT *
FROM coviddeaths AS cd
JOIN covidvaccinations AS cv
    ON cd.location = cv.location AND cd.date = cv.date;


-- ------------------------------------------------------------
-- 9. DEATH RATE BY COUNTRY (latest cumulative totals)
-- ------------------------------------------------------------
-- NOTE: continent IS NOT NULL is required here — otherwise
-- "World"/"Europe"/etc. rollup rows get mixed in with real
-- countries and skew the ranking. Fixed vs. the original draft.

SELECT
    location,
    MAX(total_deaths) AS total_deaths,
    MAX(total_cases)  AS total_cases,
    ROUND(MAX(total_deaths) * 100 / MAX(total_cases), 2) AS death_rate_pct
FROM coviddeaths
WHERE continent IS NOT NULL
GROUP BY location
ORDER BY 4 DESC;


-- ------------------------------------------------------------
-- 10. TESTING & POSITIVITY
-- ------------------------------------------------------------
-- positive_rate / tests_per_case show how aggressively each
-- country tested relative to its outbreak size. High positive
-- rates generally signal under-testing (true case counts are
-- likely higher than reported).

WITH testing AS (
    SELECT
        location, date, positive_rate, tests_per_case, total_tests_per_thousand,
        ROW_NUMBER() OVER (PARTITION BY location ORDER BY date DESC) AS row_num
    FROM covidvaccinations
    WHERE continent IS NOT NULL
      AND positive_rate IS NOT NULL
)
SELECT *
FROM testing
WHERE row_num = 1
ORDER BY positive_rate DESC;


-- Latest cumulative case/death snapshot per country
WITH deaths_rate AS (
    SELECT
        location, date, population, total_cases, total_deaths,
        ROW_NUMBER() OVER (PARTITION BY location ORDER BY date DESC) AS row_num
    FROM coviddeaths
    WHERE continent IS NOT NULL
)
SELECT *
FROM deaths_rate
WHERE row_num = 1;


-- Combined view: death rate, cases per 100k, and testing intensity
-- side by side per country. Uses TWO separate "latest" windows
-- (one for deaths, one for testing) joined on location only,
-- since each table's data isn't reported on the same dates.
WITH testing AS (
    SELECT
        location, positive_rate, tests_per_case, total_tests_per_thousand,
        ROW_NUMBER() OVER (PARTITION BY location ORDER BY date DESC) AS row_num
    FROM covidvaccinations
    WHERE positive_rate IS NOT NULL
),
deaths_rate AS (
    SELECT
        location, population, total_cases, total_deaths,
        ROW_NUMBER() OVER (PARTITION BY location ORDER BY date DESC) AS row_num
    FROM coviddeaths
    WHERE continent IS NOT NULL
)
SELECT
    d.location,
    d.population,
    d.total_cases,
    d.total_deaths,
    ROUND(d.total_deaths / d.total_cases * 100, 2) AS death_rate_pct,
    ROUND(d.total_cases / d.population * 100000, 2) AS cases_per_100k,
    t.positive_rate,
    t.tests_per_case,
    t.total_tests_per_thousand
FROM testing AS t
RIGHT JOIN deaths_rate AS d
    ON t.location = d.location AND t.row_num = 1
WHERE d.row_num = 1
ORDER BY t.positive_rate DESC;


-- ------------------------------------------------------------
-- 11. HEALTH SYSTEM STRAIN (ICU / hospital burden)
-- ------------------------------------------------------------
-- Only ~20-30 countries reported ICU/hospital occupancy data,
-- mostly in Europe + US. Peak values (not latest) matter here,
-- since we want each country's worst point of strain.

SELECT
    location,
    MAX(icu_patients_per_million)      AS peak_icu_per_million,
    MAX(hosp_patients_per_million)     AS peak_hosp_per_million,
    MAX(weekly_icu_admissions)         AS peak_weekly_icu_admissions,
    MAX(weekly_hosp_admissions)        AS peak_weekly_hosp_admissions
FROM coviddeaths
WHERE continent IS NOT NULL
GROUP BY location
HAVING peak_icu_per_million IS NOT NULL
    OR peak_hosp_per_million IS NOT NULL
ORDER BY peak_icu_per_million DESC;

-- Date each country's ICU load peaked (useful for spotting wave timing)
WITH icu_ranked AS (
    SELECT
        location, date, icu_patients_per_million,
        ROW_NUMBER() OVER (PARTITION BY location ORDER BY icu_patients_per_million DESC) AS rn
    FROM coviddeaths
    WHERE continent IS NOT NULL
      AND icu_patients_per_million IS NOT NULL
)
SELECT location, date AS peak_icu_date, icu_patients_per_million AS peak_value
FROM icu_ranked
WHERE rn = 1
ORDER BY peak_value DESC;


-- ------------------------------------------------------------
-- 12. DEMOGRAPHIC / ECONOMIC FACTORS vs. DEATH RATE
-- ------------------------------------------------------------
-- Pulls each country's latest case/death totals alongside static
-- demographic indicators (GDP, median age, diabetes prevalence,
-- hospital capacity, HDI, cardiovascular death rate) so the
-- relationship with death rate can be examined.
-- Filtered to total_cases > 1000 to exclude noise from countries
-- with only a handful of recorded cases.

WITH latest_deaths AS (
    SELECT
        location, total_cases, total_deaths, population,
        gdp_per_capita, median_age, diabetes_prevalence,
        hospital_beds_per_thousand, human_development_index,
        cardiovasc_death_rate, aged_65_older,
        ROW_NUMBER() OVER (PARTITION BY location ORDER BY date DESC) AS rn
    FROM coviddeaths
    WHERE continent IS NOT NULL
)
SELECT
    location,
    ROUND(total_deaths / total_cases * 100, 2) AS death_rate_pct,
    ROUND(total_cases / population * 100000, 2) AS cases_per_100k,
    gdp_per_capita,
    median_age,
    diabetes_prevalence,
    hospital_beds_per_thousand,
    human_development_index,
    cardiovasc_death_rate
FROM latest_deaths
WHERE rn = 1
  AND total_cases > 1000
ORDER BY death_rate_pct DESC;
