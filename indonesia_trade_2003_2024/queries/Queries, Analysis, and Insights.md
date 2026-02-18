## 1. Is Indonesia's trade over the time period concentrated among certain partners?
### Method
Herfindahl–Hirschman Index (HHI) calculated annually using partner trade share, with classification when HHI < 0.15 then "Highly Diversified", when HHI > 0.15 and < 0.25 then "Moderate Concentration", and when HHI > 0.25 then "High Concentration"

### Result
HHI remained below 0.15 throughout 2003-2024 

See SQL Query: [01_trade_partner_hhi_period.sql](../queries/01_trade_partner_hhi_period.sql)

See Table Result: [01_trade_partner_hhi_period.csv](../queries/01_trade_partner_hhi_period.csv)

### Insight
Indonesia’s trade partner concentration, measured using the Herfindahl–Hirschman Index (HHI), remains consistently below 0.15 throughout 2003–2024, indicating a highly diversified partner structure. Notably, concentration declines significantly after 2015, suggesting an expansion or redistribution of trade across a broader set of partner countries.

## 2. Which of Indonesia's trade partners are considered main partners and non-main partners over the time period?
### Method
The threshold for a country to be acknowledged as a main partners is if their trade share equal to or more than (>=) 0.025 or around 3% (rounded up). The reason as to why the threshold is too low is because the highly diversified Indonesia trade share partners.  

### Result
Only a small group of partners across the period acknowledged as main trade partners

See SQL Query: [02_main_vs_non_main_partners.sql](../queries/02_main_vs_non_main_partners.sql)

See Table Result: [02_main_vs_non_main_partners.csv](../queries/02_main_vs_non_main_partners.csv)

### Insight
Across the observed period, Indonesia’s trade is consistently concentrated among a relatively small group of partners. A limited number of countries account for more than 2.5% of total annual trade, indicating that Indonesia’s external trade relationships are structurally partner-dependent rather than evenly distributed. A 2.5% threshold was chosen to identify structurally significant trade partners while excluding minor trading relationships that contribute marginally to total trade value.

## 3. Which region dominates Indonesia's trade over the time period?
### Method
Calculated the yearly region trade share based on the total trade yearly 

### Result
Across the period, the main trade partners are countries from the region of Asia

See SQL Query: [03_region_share.sql](../queries/03_region_share.sql)

See Table Result: [03_region_share.csv](../queries/03_region_share.csv)

### Insight
Indonesia’s trade is structurally dominated by Asia throughout 2003–2024. While Asia’s share declines significantly after 2014, falling from above 65% to around 47%, it remains the largest trading region. The post-2014 period shows increasing regional diversification, with Europe’s share doubling and Africa’s share rising steadily. However, trade remains concentrated in Asia and Europe combined, which account for over 70% of total trade in recent years.

## 4. Is Indonesia's trade concentrated across product sectors (HS Sections)?
### Method
HHI calculated across the entire product sectors (HS Sections), with classification when HHI < 0.15 then "Highly Diversified", when HHI > 0.15 and < 0.25 then "Moderate Concentration", and when HHI > 0.25 then "High Concentration"

### Result
With the HHI value of 0.072 (rounded up) for all product sectors, this shows that Indonesia's trade is not concentrated to a specific product sector/highly diversified

See SQL Query: [04_sector_hhi.sql](../queries/04_sector_hhi.sql)

See Table Result: [04_sector_hhi.csv](../queries/04_sector_hhi.csv)

### Insight
Indonesia’s trade across HS Sections over the 2003–2024 period exhibits a low concentration level (HHI = 0.072), indicating that trade value is relatively distributed across multiple product sectors rather than dominated by a small number of sections.

## 5. Is Indonesia's trade more concentrated at the product sector level (HS Sections) or at the product level (HS2 Codes)?
### Method
HHI calculated yearly using product sector level and product level trade share, with classification when HHI < 0.15 then "Highly Diversified", when HHI > 0.15 and < 0.25 then "Moderate Concentration", and when HHI > 0.25 then "High Concentration"

### Result
Across the entire period, Indonesia's trade is highly diversified at the product sector level and the product level with exception that in 2005 and 2006, the product level is more diversified than the product sector level.

See SQL Query: [05_sector_vs_hs2_comparison.sql](../queries/05_sector_vs_hs2_comparison.sql)

See Table Result: [05_sector_vs_hs2_comparison.csv](../queries/05_sector_vs_hs2_comparison.csv)

### Insight
Across the 2003–2024 period, Indonesia’s trade concentration is consistently higher at the HS Section level than at the HS2 product level. This indicates that while trade may rely relatively more on certain broad sectors, diversification occurs within those sectors across multiple detailed product categories.

## 6. Is Indonesia dependent on imports for certain product sectors (HS Sections) or products (HS2 Codes)?
### Method
Calculated the trade balance at the product sectors level and the products level to know which sectors or products that have negative value (deficit)

### Result
At the product level, Indonesia has import dependence on Cereals product. Meanwhile, Indonesia has no import dependence at the product sectors level.

See SQL Query (Sectors): [06_import_dependency_sectors.sql](../queries/06_import_dependency_sectors.sql)

See Table Result (Sectors): [06_import_dependency_sectors.csv](../queries/06_import_dependency_sectors.csv)

See SQL Query (Products): [06_import_dependency_products.sql](../queries/06_import_dependency_products.sql)

See Table Result (Products): [06_import_dependency_products.csv](../queries/06_import_dependency_products.csv)

### Insight
Indonesia’s trade structure over 2003–2024 shows strong cumulative surpluses in textiles, chemicals, processed foods, and selected manufacturing sectors.
However, product-level analysis reveals structural import dependence in cereals and certain energy-related commodities, highlighting sectoral asymmetries within broader trade categories.

## 7. Which product sectors (HS Sections) generate persistent trade surpluses or deficits?
### Query
``` SQL
WITH section_value_yearly AS (
	SELECT
		indonesia_trade_2003_2024.trade.year,
		indonesia_trade_2003_2024.hs2022.hs_section_code,
		indonesia_trade_2003_2024.hs2022.hs_section_name,
		SUM(CASE WHEN indonesia_trade_2003_2024.trade.flow = 'Import' THEN indonesia_trade_2003_2024.trade.trade_value_usd ELSE 0 END) AS import_value,
		SUM(CASE WHEN indonesia_trade_2003_2024.trade.flow = 'Export' THEN indonesia_trade_2003_2024.trade.trade_value_usd ELSE 0 END) AS export_value
	FROM indonesia_trade_2003_2024.trade
	LEFT JOIN indonesia_trade_2003_2024.hs2022 ON indonesia_trade_2003_2024.trade.commodity_code = indonesia_trade_2003_2024.hs2022.hs2_code
	GROUP BY 
		indonesia_trade_2003_2024.trade.year,
		indonesia_trade_2003_2024.hs2022.hs_section_code,
		indonesia_trade_2003_2024.hs2022.hs_section_name
),
	section_trade_balance AS (
	SELECT
		*,
		(section_value_yearly.export_value-section_value_yearly.import_value) AS section_trade_balance
	FROM section_value_yearly
),
	section_surplus_deficit AS (
	SELECT
		section_trade_balance.hs_section_code,
		section_trade_balance.hs_section_name,
		COUNT(CASE WHEN section_trade_balance < 0 THEN 1 END) AS deficit_years,
		COUNT(CASE WHEN section_trade_balance > 0 THEN 1 END) AS surplus_years
	FROM section_trade_balance
	GROUP BY 
		section_trade_balance.hs_section_code,
		section_trade_balance.hs_section_name
		
)
SELECT 
	section_surplus_deficit.hs_section_code,
	section_surplus_deficit.hs_section_name,
	CASE 
		WHEN section_surplus_deficit.deficit_years >= 15 THEN 'Persistent Deficit' 
		WHEN section_surplus_deficit.surplus_years >= 15 THEN 'Persistent Surplus'
		ELSE 'Mixed'
	END AS year_category
FROM section_surplus_deficit
;
```
### Result
|hs_section_code	|hs_section_name	|year_category	|
| ---------- | ---------- | ---------- |
|1	|Live Animals; Animal Products	|Persistent Surplus	|
|2	|Vegetable Products	|Mixed	|
|3	|Animal, Vegetable Or Microbial Fats And Oils And Their Cleavage Products; Prepared Edible Fats; Animal Or Vegetable Waxes	|Persistent Surplus	|
|4	|Prepared Foodstuffs; Beverages, Spirits And Vinegar; Tobacco And Manufactured Tobacco Substitutes; Products, Whether Or Not Containing Nicotine, Intended For Inhalation Without Combustion; Other Nicotine Containing Products Intended For The Intake Of Nicotine Into The Human Body	|Mixed	|
|5	|Mineral Products	|Persistent Surplus	|
|6	|Products Of The Chemical Or Allied Industries	|Mixed	|
|7	|Plastics And Articles Thereof; Rubber And Articles Thereof	|Persistent Surplus	|
|8	|Raw Hides And Skins, Leather, Furskins And Articles Thereof; Saddlery And Harness; Travel Goods, Handbags And Similar Containers; Articles Of Animal Gut (Other Than Silk-Worm Gut)	|Persistent Surplus	|
|9	|Wood And Articles Of Wood; Wood Charcoal; Cork And Articles Of Cork; Manufactures Of Straw, Of Esparto Or Of Other Plaiting Materials; Basketware And Wickerwork	|Persistent Surplus	|
|10	|Pulp Of Wood Or Of Other Fibrous Cellulosic Material; Recovered (Waste And Scrap) Paper Or Paperboard; Paper And Paperboard And Articles Thereof	|Persistent Surplus	|
|11	|Textiles And Textile Articles	|Persistent Surplus	|
|12	|Footwear, Headgear, Umbrellas, Sun Umbrellas, Walking-Sticks, Seat-Sticks, Whips, Riding-Crops And Parts Thereof; Prepared Feathers And Articles Made Therewith; Artificial Flowers; Articles Of Human Hair	|Persistent Surplus	|
|13	|Articles Of Stone, Plaster, Cement, Asbestos, Mica Or Similar Materials; Ceramic Products; Glass And Glassware	|Persistent Surplus	|
|14	|Natural Or Cultured Pearls, Precious Or Semi-Precious Stones, Precious Metals, Metals Clad With Precious Metal And Articles Thereof; Imitation Jewellery; Coin	|Persistent Surplus	|
|15	|Base Metals And Articles Of Base Metal	|Mixed	|
|16	|Machinery And Mechanical Appliances; Electrical Equipment; Parts Thereof; Sound Recorders And Reproducers, Television Image And Sound Recorders And Reproducers, And Parts And Accessories Of Such Articles	|Persistent Surplus	|
|17	|Vehicles, Aircraft, Vessels And Associated Transport Equipment	|Mixed	|
|18	|Optical, Photographic, Cinematographic, Measuring, Checking, Precision, Medical Or Surgical Instruments And Apparatus; Clocks And Watches; Musical Instruments; Parts And Accessories Thereof	|Persistent Surplus	|
|19	|Arms And Ammunition; Parts And Accessories Thereof	|Persistent Deficit	|
|20	|Miscellaneous Manufactured Articles	|Persistent Surplus	|
|21	|Works Of Art, Collectors' Pieces And Antiques	|Persistent Surplus	|
|22	|Other Products	|Persistent Surplus	|

### Insight
Indonesia’s sector-level trade balance over 2003–2024 indicates persistent structural surpluses in resource-based and labor-intensive industries, including mineral products, fats and oils, textiles, wood products, plastics, and paper. These sectors consistently generated export earnings across most years, reflecting Indonesia’s comparative advantages in natural resources and downstream processing.

At the same time, several industrial and capital-intensive sectors — such as chemicals, base metals, and vehicles — display mixed trade positions, suggesting cyclical sensitivity and ongoing import dependence for strategic inputs. Notably, arms and ammunition remain structurally deficit, indicating sustained reliance on foreign supply in defense-related products.

## 8. Are there trade partners that dominate specific product sectors (HS Sections)?
### Query
``` SQL
WITH section_value AS (
	SELECT 
		indonesia_trade_2003_2024.hs2022.hs_section_code,
		indonesia_trade_2003_2024.hs2022.hs_section_name,
		SUM(indonesia_trade_2003_2024.trade.trade_value_usd) AS section_value
	FROM indonesia_trade_2003_2024.trade
	LEFT JOIN indonesia_trade_2003_2024.hs2022 ON indonesia_trade_2003_2024.trade.commodity_code = indonesia_trade_2003_2024.hs2022.hs2_code
	GROUP BY
		indonesia_trade_2003_2024.hs2022.hs_section_code,
		indonesia_trade_2003_2024.hs2022.hs_section_name
),
	country_section_value AS (
	SELECT
		COALESCE(indonesia_trade_2003_2024.unsd_methodology.country_name, indonesia_trade_2003_2024.helper.country_unsd, indonesia_trade_2003_2024.trade.partner_name) AS partner_name,
		indonesia_trade_2003_2024.hs2022.hs_section_code,
		indonesia_trade_2003_2024.hs2022.hs_section_name,
		SUM(indonesia_trade_2003_2024.trade.trade_value_usd) AS country_section_value
	FROM indonesia_trade_2003_2024.trade
	LEFT JOIN indonesia_trade_2003_2024.helper ON indonesia_trade_2003_2024.trade.partner_name = indonesia_trade_2003_2024.helper.country_asean
	LEFT JOIN indonesia_trade_2003_2024.unsd_methodology ON COALESCE (indonesia_trade_2003_2024.helper.country_unsd, indonesia_trade_2003_2024.trade.partner_name) = indonesia_trade_2003_2024.unsd_methodology.country_name
	LEFT JOIN indonesia_trade_2003_2024.hs2022 ON indonesia_trade_2003_2024.trade.commodity_code = indonesia_trade_2003_2024.hs2022.hs2_code
	GROUP BY
		COALESCE(indonesia_trade_2003_2024.unsd_methodology.country_name, indonesia_trade_2003_2024.helper.country_unsd, indonesia_trade_2003_2024.trade.partner_name),
		indonesia_trade_2003_2024.hs2022.hs_section_code,
		indonesia_trade_2003_2024.hs2022.hs_section_name
),
	country_section_share AS (
	SELECT
		country_section_value.partner_name,
		country_section_value.hs_section_code,
		country_section_value.hs_section_name,
		country_section_value.country_section_value,
		(country_section_value.country_section_value/section_value.section_value) AS country_section_share
	FROM country_section_value
	LEFT JOIN section_value ON country_section_value.hs_section_code = section_value.hs_section_code
)
SELECT
*
FROM country_section_share
WHERE country_section_share.country_section_share >= 0.20
ORDER BY country_section_share.country_section_share DESC
;
```
### Result
|partner_name	|hs_section_code	|hs_section_name	|country_section_value	|country_section_share	|
| ---------- | ---------- | ---------- | ---------- | ---------- |
|Japan	|19	|Arms And Ammunition; Parts And Accessories Thereof	|9350143679	|0.385796928053828	|
|Singapore	|21	|Works Of Art, Collectors' Pieces And Antiques	|14497754415	|0.272172516852961	|
|United States of America	|21	|Works Of Art, Collectors' Pieces And Antiques	|13399042903	|0.251545937801038	|

### Insight
Trade partner dominance at the HS Section level is limited. Only a small number of sectors show high concentration, such as Arms and Ammunition (Japan ~39%) and Works of Art (Singapore and the United States each above 25%). Most major trade sectors remain diversified across multiple partners, suggesting relatively low partner-level dependency at the aggregated sector level.
