WITH yearly_trade AS (
	SELECT 
		indonesia_trade_2003_2024.trade.year,
		SUM(indonesia_trade_2003_2024.trade.trade_value_usd) AS yearly_trade
	FROM indonesia_trade_2003_2024.trade
	GROUP BY
		indonesia_trade_2003_2024.trade.year
),
	partner_yearly_trade AS (
	SELECT
		indonesia_trade_2003_2024.trade.year,
		COALESCE (indonesia_trade_2003_2024.unsd_methodology.country_name, indonesia_trade_2003_2024.helper.country_unsd, indonesia_trade_2003_2024.trade.partner_name) AS partner_name,
		SUM(indonesia_trade_2003_2024.trade.trade_value_usd) AS partner_yearly_trade
	FROM indonesia_trade_2003_2024.trade
	LEFT JOIN indonesia_trade_2003_2024.helper ON indonesia_trade_2003_2024.trade.partner_name = indonesia_trade_2003_2024.helper.country_asean
	LEFT JOIN indonesia_trade_2003_2024.unsd_methodology ON COALESCE (indonesia_trade_2003_2024.helper.country_unsd, indonesia_trade_2003_2024.trade.partner_name) = indonesia_trade_2003_2024.unsd_methodology.country_name
	GROUP BY 
		indonesia_trade_2003_2024.trade.year,
		COALESCE (indonesia_trade_2003_2024.unsd_methodology.country_name, indonesia_trade_2003_2024.helper.country_unsd, indonesia_trade_2003_2024.trade.partner_name)
),
	partner_yearly_share AS (
	SELECT
		partner_yearly_trade.year,
		partner_yearly_trade.partner_name,
		(partner_yearly_trade.partner_yearly_trade/yearly_trade.yearly_trade) AS partner_yearly_share
	FROM partner_yearly_trade
	LEFT JOIN yearly_trade ON partner_yearly_trade.year = yearly_trade.year
)

SELECT 
	partner_yearly_share.year,
	ROUND(SUM(partner_yearly_share.partner_yearly_share*partner_yearly_share.partner_yearly_share),5) AS hhi_yearly,
	CASE
		WHEN ROUND(SUM(partner_yearly_share.partner_yearly_share*partner_yearly_share.partner_yearly_share),5) < 0.15 THEN 'Highly Diversified'
		WHEN ROUND(SUM(partner_yearly_share.partner_yearly_share*partner_yearly_share.partner_yearly_share),5) > 0.15 AND ROUND(SUM(partner_yearly_share.partner_yearly_share*partner_yearly_share.partner_yearly_share),5) < 0.25 THEN 'Moderate Concentration'
		ELSE 'High Concentration'
	END AS hhi_category
FROM partner_yearly_share
GROUP BY partner_yearly_share.year
ORDER BY partner_yearly_share.year ASC
;