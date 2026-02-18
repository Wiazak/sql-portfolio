WITH hs2_value AS (
	SELECT
		indonesia_trade_2003_2024.hs2022.hs_section_code,
		indonesia_trade_2003_2024.hs2022.hs_section_name,
		indonesia_trade_2003_2024.hs2022.hs2_code,
		indonesia_trade_2003_2024.hs2022.hs2_commodity_name,
		SUM(CASE WHEN indonesia_trade_2003_2024.trade.flow = 'Import' THEN indonesia_trade_2003_2024.trade.trade_value_usd ELSE 0 END) AS hs2_import,
		SUM(CASE WHEN indonesia_trade_2003_2024.trade.flow = 'Export' THEN indonesia_trade_2003_2024.trade.trade_value_usd ELSE 0 END) AS hs2_export
	FROM indonesia_trade_2003_2024.trade
	LEFT JOIN indonesia_trade_2003_2024.hs2022 ON indonesia_trade_2003_2024.trade.commodity_code = indonesia_trade_2003_2024.hs2022.hs2_code
	GROUP BY
		indonesia_trade_2003_2024.hs2022.hs_section_code,
		indonesia_trade_2003_2024.hs2022.hs_section_name,
		indonesia_trade_2003_2024.hs2022.hs2_code,
		indonesia_trade_2003_2024.hs2022.hs2_commodity_name
)
SELECT
	*,
	(hs2_value.hs2_export-hs2_value.hs2_import) AS hs2_trade_balance
FROM hs2_value
ORDER BY hs2_trade_balance DESC
;