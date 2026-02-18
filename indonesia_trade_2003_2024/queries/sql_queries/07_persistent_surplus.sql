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