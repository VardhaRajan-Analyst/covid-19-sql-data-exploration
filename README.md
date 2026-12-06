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
- [Add 2-3 real findings from your results]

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
