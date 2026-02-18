WITH total_trade AS (
	SELECT
		SUM(indonesia_trade_2003_2024.trade.trade_value_usd) AS total_trade
	FROM indonesia_trade_2003_2024.trade
),
	section_total AS (
	SELECT
		indonesia_trade_2003_2024.hs2022.hs_section_code,
		indonesia_trade_2003_2024.hs2022.hs_section_name,
		SUM(indonesia_trade_2003_2024.trade.trade_value_usd) AS section_total
	FROM indonesia_trade_2003_2024.trade
	LEFT JOIN indonesia_trade_2003_2024.hs2022 ON indonesia_trade_2003_2024.trade.commodity_code = indonesia_trade_2003_2024.hs2022.hs2_code
	GROUP BY 
		indonesia_trade_2003_2024.hs2022.hs_section_code,
		indonesia_trade_2003_2024.hs2022.hs_section_name
),
	section_share AS (
	SELECT 
		section_total.hs_section_code,
		section_total.hs_section_name,
		(section_total.section_total/total_trade.total_trade) AS section_share
	FROM section_total
	CROSS JOIN total_trade
)
SELECT
	SUM(section_share.section_share*section_share.section_share) AS hhi_section,
	CASE
		WHEN SUM(section_share.section_share*section_share.section_share) < 0.15 THEN 'Highly Diversified'
		WHEN SUM(section_share.section_share*section_share.section_share) > 0.15 AND SUM(section_share.section_share*section_share.section_share) < 0.25 THEN 'Moderate Concentration'
		ELSE 'High Concentration'
	END AS hhi_category
FROM section_share
;