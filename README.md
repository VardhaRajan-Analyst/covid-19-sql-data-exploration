# COVID-19 Data Exploration with SQL

Exploring global COVID-19 cases, deaths, testing, vaccinations,
and hospital strain using MySQL.

## Dataset
Source: [Our World in Data](https://ourworldindata.org/covid-deaths)
Period: Jan 2020 – Apr 2021
Tables: `CovidDeaths`, `CovidVaccinations`

## Tools & Skills
- MySQL 8.0
- Joins, CTEs, Window Functions (`LAG`, `ROW_NUMBER`)
- Stored Procedures
- Data cleaning and type conversion
- Aggregations and population-normalized metrics

## Questions Answered
1. Which countries had the most cases and deaths?
2. What percentage of each population was infected or vaccinated?
3. How did cases change month over month? (reusable stored procedure)
4. Which countries had the highest death rate?
5. How did testing and positivity rates compare?
6. When did ICU/hospital strain peak by country?
7. How do GDP, median age, and diabetes relate to death rate?

## Key Findings

- **Largest outbreaks (absolute):** The United States recorded the most cases
  (~32.3M) and deaths (~576K), followed by India (~19.2M cases) and Brazil
  (~14.7M cases, ~404K deaths). Globally, ~151M cases and ~3.18M deaths were
  reported by April 2021 (a 2.1% death rate).

- **Per-capita view changes the ranking:** Normalized by population, Central
  and Eastern European countries were hit hardest. Among countries with 1M+
  people, Czechia had the highest share of its population infected (15.2%),
  followed by Slovenia (11.6%), Bahrain (10.4%) and Serbia (10.1%). Hungary
  (0.29%), Czechia (0.27%) and Bosnia and Herzegovina (0.26%) had the
  highest deaths as a share of population.

- **Death rate varied widely:** Among countries with 1,000+ cases, Yemen had
  the highest case fatality rate (19.4%), followed by Mexico (9.3%) and Syria
  (7.0%), compared with the 2.1% global average. High rates in countries with
  limited testing likely reflect under-detected cases.

- **Testing exposed the gaps:** Ecuador (39.8%), Paraguay (36.6%) and
  Argentina (30.7%) had the highest positive rates in their latest reports,
  meaning only about 2.5 to 3.3 tests per confirmed case, a sign that
  true infections were likely higher than reported. Australia, New Zealand,
  Singapore and Vietnam had positive rates around 0.1%.

- **Health system strain peaked in Europe:** Only 23 countries reported ICU
  data. Czechia hit the highest ICU load (193 patients per million on
  16 Mar 2021), ahead of Belgium (127, Nov 2020) and Bulgaria (117, Apr 2021).
  Bulgaria had the highest hospital load (1,533 per million, Apr 2021).

- **Vaccination rollout:** Israel led among larger countries with ~121 doses
  per 100 people. The US administered the most doses of any country with
  people-level data (~240M), while India reached ~11 doses per 100 people,
  with its second wave surging in April 2021 (~6.9M new cases that month,
  up from ~1.1M in March).

- **Wealth and age tracked with reported cases, not death rate:** Across 177
  countries, higher HDI (rank correlation 0.74), GDP per capita (0.68) and
  median age (0.68) were associated with more reported cases per 100k,
  likely because richer countries test more. None of these factors showed a
  meaningful relationship with death rate (correlations between -0.14 and 0.11).

## Sample Output
![Death rate by country](image/Death%20rate%20by%20country.png)

![Percent of population infected](image/Percent%20of%20population%20infected.png)
## How to Run
1. Download the dataset from OWID and save the CSVs.
2. Create the tables (or import the CSVs with MySQL Workbench).
3. Update the `LOAD DATA INFILE` file paths in the script to match your machine.
4. Run `covid_data_exploration.sql`.

## Author
[Vardha Rajan] | [https://www.linkedin.com/in/rajanvardha]
