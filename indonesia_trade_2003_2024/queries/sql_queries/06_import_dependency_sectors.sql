WITH section_value AS (
	SELECT
		indonesia_trade_2003_2024.hs2022.hs_section_code,
		indonesia_trade_2003_2024.hs2022.hs_section_name,
		SUM(CASE WHEN indonesia_trade_2003_2024.trade.flow = 'Import' THEN indonesia_trade_2003_2024.trade.trade_value_usd ELSE 0 END) AS section_import,
		SUM(CASE WHEN indonesia_trade_2003_2024.trade.flow = 'Export' THEN indonesia_trade_2003_2024.trade.trade_value_usd ELSE 0 END) AS section_export
	FROM indonesia_trade_2003_2024.trade
	LEFT JOIN indonesia_trade_2003_2024.hs2022 ON indonesia_trade_2003_2024.trade.commodity_code = indonesia_trade_2003_2024.hs2022.hs2_code
	GROUP BY 
		indonesia_trade_2003_2024.hs2022.hs_section_code,
		indonesia_trade_2003_2024.hs2022.hs_section_name
		
)
SELECT 
	*,
	(section_value.section_export-section_value.section_import) AS section_trade_balance
FROM section_value
ORDER BY section_trade_balance DESC
;