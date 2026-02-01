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

### Raw Data Handling
As the raw data from Trademap is not exactly in a cleaned/ready-to-use format, I need to create a raw data table so I could clean it later on for analysis

CREATE TABLE indonesia_trade_2015_2024.trade_raw (
	kolom_kode TEXT,
	nama_produk TEXT,
	tahun_2015 TEXT,
	tahun_2016 TEXT,
	tahun_2017 TEXT,
	tahun_2018 TEXT,
	tahun_2019 TEXT,
	tahun_2020 TEXT,
	tahun_2021 TEXT,
	tahun_2022 TEXT,
	tahun_2023 TEXT,
	tahun_2024 TEXT,
	col13 TEXT,
	col14 TEXT,
	col15 TEXT,
	col16 TEXT,
    col17 TEXT,
    col18 TEXT,
    col19 TEXT,
    col20 TEXT,
    col21 TEXT,
    col22 TEXT,
    col23 TEXT,
    col24 TEXT,
    col25 TEXT,
    col26 TEXT,
    col27 TEXT,
    col28 TEXT,
    col29 TEXT,
    col30 TEXT,
    col31 TEXT,
    col32 TEXT,
	col33 TEXT,
	col34 TEXT
);
