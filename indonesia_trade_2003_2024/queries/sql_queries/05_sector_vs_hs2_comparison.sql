WITH yearly_trade AS (
	SELECT 
		indonesia_trade_2003_2024.trade.year,
		SUM(indonesia_trade_2003_2024.trade.trade_value_usd) AS yearly_trade
	FROM indonesia_trade_2003_2024.trade
	GROUP BY indonesia_trade_2003_2024.trade.year
),
	hs2_yearly_trade AS (
	SELECT
		indonesia_trade_2003_2024.trade.year,
		indonesia_trade_2003_2024.hs2022.hs2_code,
		indonesia_trade_2003_2024.hs2022.hs2_commodity_name,
		SUM(indonesia_trade_2003_2024.trade.trade_value_usd) AS hs2_yearly_trade
	FROM indonesia_trade_2003_2024.trade
	LEFT JOIN indonesia_trade_2003_2024.hs2022 ON indonesia_trade_2003_2024.trade.commodity_code = indonesia_trade_2003_2024.hs2022.hs2_code
	GROUP BY
		indonesia_trade_2003_2024.trade.year,
		indonesia_trade_2003_2024.hs2022.hs2_code,
		indonesia_trade_2003_2024.hs2022.hs2_commodity_name
),
	section_yearly_trade AS (
	SELECT
		indonesia_trade_2003_2024.trade.year,
		indonesia_trade_2003_2024.hs2022.hs_section_code,
		indonesia_trade_2003_2024.hs2022.hs_section_name,
		SUM(indonesia_trade_2003_2024.trade.trade_value_usd) AS section_yearly_trade
	FROM indonesia_trade_2003_2024.trade
	LEFT JOIN indonesia_trade_2003_2024.hs2022 ON indonesia_trade_2003_2024.trade.commodity_code = indonesia_trade_2003_2024.hs2022.hs2_code
	GROUP BY
		indonesia_trade_2003_2024.trade.year,
		indonesia_trade_2003_2024.hs2022.hs_section_code,
		indonesia_trade_2003_2024.hs2022.hs_section_name
),
	hs2_yearly_share AS(
	SELECT
		hs2_yearly_trade.year,
		hs2_yearly_trade.hs2_code,
		hs2_yearly_trade.hs2_commodity_name,
		(hs2_yearly_trade.hs2_yearly_trade/yearly_trade.yearly_trade) AS hs2_yearly_share
	FROM hs2_yearly_trade
	LEFT JOIN yearly_trade ON hs2_yearly_trade.year = yearly_trade.year
),
	section_yearly_share AS(
	SELECT
		section_yearly_trade.year,
		section_yearly_trade.hs_section_code,
		section_yearly_trade.hs_section_name,
		(section_yearly_trade.section_yearly_trade/yearly_trade.yearly_trade) AS section_yearly_share
	FROM section_yearly_trade
	LEFT JOIN yearly_trade ON section_yearly_trade.year = yearly_trade.year
),
	hs2_yearly_hhi AS (
	SELECT 
		hs2_yearly_share.year,
		SUM(hs2_yearly_share.hs2_yearly_share*hs2_yearly_share.hs2_yearly_share) AS hs2_yearly_hhi,
		CASE
			WHEN SUM(hs2_yearly_share.hs2_yearly_share*hs2_yearly_share.hs2_yearly_share) < 0.15 THEN 'Highly Diversified'
			WHEN SUM(hs2_yearly_share.hs2_yearly_share*hs2_yearly_share.hs2_yearly_share) > 0.15 AND SUM(hs2_yearly_share.hs2_yearly_share*hs2_yearly_share.hs2_yearly_share) < 0.25 THEN 'Moderate Concentration'
			ELSE 'High Concentration'
		END AS hs2_hhi_category
	FROM hs2_yearly_share
	GROUP BY hs2_yearly_share.year
),
	section_yearly_hhi AS (
	SELECT
		section_yearly_share.year,
		SUM(section_yearly_share.section_yearly_share*section_yearly_share.section_yearly_share) AS section_yearly_hhi,
		CASE
			WHEN SUM(section_yearly_share.section_yearly_share*section_yearly_share.section_yearly_share) < 0.15 THEN 'Highly Diversified'
			WHEN SUM(section_yearly_share.section_yearly_share*section_yearly_share.section_yearly_share) > 0.15 AND SUM(section_yearly_share.section_yearly_share*section_yearly_share.section_yearly_share) < 0.25 THEN 'Moderate Concentration'
			ELSE 'High Concentration'
		END AS section_hhi_category
	FROM section_yearly_share
	GROUP BY section_yearly_share.year
)
SELECT
	section_yearly_hhi.year,
	section_yearly_hhi.section_yearly_hhi,
	section_yearly_hhi.section_hhi_category,
	hs2_yearly_hhi.hs2_yearly_hhi,
	hs2_yearly_hhi.hs2_hhi_category
FROM section_yearly_hhi
LEFT JOIN hs2_yearly_hhi ON section_yearly_hhi.year = hs2_yearly_hhi.year
;