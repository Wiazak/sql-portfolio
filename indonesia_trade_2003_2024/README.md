# Indonesia Trade Analysis 2003-2024
Comprehensive SQL-based analysis of Indonesia’s international trade structure from 2003 to 2024, focusing on partner concentration, sectoral performance, trade balance persistence, and import dependency.

## Project Overview
This project analyzes Indonesia’s export and import patterns using PostgreSQL.
The objective is to evaluate:

- Trade partner concentration and diversification
- Structural trade surpluses and deficits
- Sectoral dominance and product-level asymmetries
- Import dependency risks
- Regional trade dynamics

The analysis applies structured SQL queries, modular CTE design, and concentration metrics such as the Herfindahl–Hirschman Index (HHI).

## Objectives
- Assess whether Indonesia’s trade is concentrated among a small number of partners
- Identify persistent trade surplus and deficit sectors
- Compare sector-level vs product-level trade structure
- Evaluate structural import dependence
- Determine whether specific trade partners dominate certain sectors

## Data Sources
- ASEAN Trade statistics from https://data.aseanstats.org/trade-annually
- World Customs Organization (WCO)'s Harmonized System 2022 from https://www.wcoomd.org/en/topics/nomenclature/instrument-and-tools/hs-nomenclature-2022-edition/hs-nomenclature-2022-edition.aspx
- UN Statistics Division for Country name, region, and sub-region from https://unstats.un.org/unsd/methodology/m49/overview/ 

## Database
- PostgreSQL

## Folder Structure
- `schema/` – table definitions and ERD
- `raw_data/` – CSV files for the raw data
- `data_insertion/` – queries for the first time data insertion
- `queries/` – queries, analysis, and insights

## Key Questions
- Is Indonesia’s trade concentrated among certain partners?
- Who are the main vs non-main trading partners?
- Which region dominates Indonesia’s trade?
- Are specific sectors structurally concentrated?
- Which sectors generate persistent trade surpluses or deficits?
- Does product-level analysis reveal structural import dependency?
- Do certain trade partners dominate specific product sectors?

## Findings
- Indonesia’s trade partner structure remains highly diversified (HHI consistently < 0.15).
- Asia structurally dominates trade flows across the full period.
- Persistent trade surpluses exist in textiles, vegetable oils, and several manufacturing sectors.
- Product-level analysis reveals structural import dependence in cereals and selected energy-related commodities.
- Sector-level diversification is stronger than product-level diversification, highlighting hidden structural asymmetries.
