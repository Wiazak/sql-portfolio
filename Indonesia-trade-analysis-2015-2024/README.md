# Indonesia Trade Analysis 2015-2024

SQL analysis related to Indonesia's trade data.

## Objective
Analyze Indonesia’s export and import patterns between 2015–2024 using SQL.

## Data Source
- Public trade statistics (BPS / UN Comtrade)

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
