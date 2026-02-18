WITH yearly_trade AS (
	SELECT 
		indonesia_trade_2003_2024.trade.year,
		SUM(indonesia_trade_2003_2024.trade.trade_value_usd) AS yearly_trade
	FROM indonesia_trade_2003_2024.trade
	GROUP BY
		indonesia_trade_2003_2024.trade.year
),
	region_yearly_trade AS (
	SELECT
		indonesia_trade_2003_2024.trade.year,
		indonesia_trade_2003_2024.unsd_methodology.region_name,
		SUM(indonesia_trade_2003_2024.trade.trade_value_usd) AS region_yearly_trade
	FROM indonesia_trade_2003_2024.trade
	LEFT JOIN indonesia_trade_2003_2024.helper ON indonesia_trade_2003_2024.trade.partner_name = indonesia_trade_2003_2024.helper.country_asean
	LEFT JOIN indonesia_trade_2003_2024.unsd_methodology ON COALESCE(indonesia_trade_2003_2024.helper.country_unsd, indonesia_trade_2003_2024.trade.partner_name) = indonesia_trade_2003_2024.unsd_methodology.country_name
	GROUP BY
		indonesia_trade_2003_2024.trade.year,
		indonesia_trade_2003_2024.unsd_methodology.region_name
),
	region_yearly_share AS (
	SELECT
		region_yearly_trade.year,
		region_yearly_trade.region_name,
		(region_yearly_trade.region_yearly_trade/yearly_trade.yearly_trade) AS region_yearly_share
	FROM region_yearly_trade
	LEFT JOIN yearly_trade ON region_yearly_trade.year = yearly_trade.year
),
	region_yearly_rank AS (
	SELECT
		region_yearly_share.year,
		region_yearly_share.region_name,
		region_yearly_share.region_yearly_share,
		ROW_NUMBER () OVER (PARTITION BY region_yearly_share.year ORDER BY region_yearly_share.region_yearly_share DESC) AS region_yearly_rank
	FROM region_yearly_share
)
SELECT *
FROM region_yearly_rank
;