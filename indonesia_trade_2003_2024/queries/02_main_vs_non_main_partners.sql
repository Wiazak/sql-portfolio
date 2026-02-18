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
		ROUND((partner_yearly_trade.partner_yearly_trade/yearly_trade.yearly_trade),7) AS partner_yearly_share
	FROM partner_yearly_trade
	LEFT JOIN yearly_trade ON partner_yearly_trade.year = yearly_trade.year
),
	partner_yearly_rank AS(
	SELECT 
		partner_yearly_share.year,
		partner_yearly_share.partner_name,
		partner_yearly_share.partner_yearly_share,
		ROW_NUMBER () OVER (PARTITION BY partner_yearly_share.year ORDER BY partner_yearly_share.partner_yearly_share DESC) AS partner_yearly_rank
	FROM partner_yearly_share
)

SELECT 
	*,
	CASE
		WHEN partner_yearly_share >= 0.025 THEN 'Main Partner'
		ELSE 'Non-Main Partner'
	END AS partner_category
FROM partner_yearly_rank
ORDER BY year ASC, partner_yearly_rank ASC
;