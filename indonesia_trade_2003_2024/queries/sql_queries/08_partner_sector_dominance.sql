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