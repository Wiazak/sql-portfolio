# Indonesia Trade Analysis 2003-2024

SQL analysis related to Indonesia's trade data.

## Objective
Analyze Indonesia’s export and import patterns between 2003–2024 using SQL.

## Data Source
- Trade statistics from https://data.aseanstats.org/trade-annually
- World Customs Organization (WCO)'s Harmonized System 2022 from https://www.wcoomd.org/en/topics/nomenclature/instrument-and-tools/hs-nomenclature-2022-edition/hs-nomenclature-2022-edition.aspx
- Country name, region, and sub-region from https://unstats.un.org/unsd/methodology/m49/overview/ 

## Database
- PostgreSQL

## Folder Structure
- `schema/` – table definitions
- `data/` – CSV files
- `queries/` – analysis queries

## Key Questions
- Who are Indonesia’s top trading partners?
- How has the trade balance evolved over time?
- Which commodities dominate exports and imports?

### Importing Data

CREATE TABLE indonesia_trade_2003_2024.trade (
	Reporter TEXT,
	Year INTEGER,
	Period TEXT,
	Flow TEXT,
	Partner_name TEXT,
	Partner_code TEXT,
	Commodity_code INTEGER,
	Commodity_name TEXT,
	Trade_Value_US$ DECIMAL
);
