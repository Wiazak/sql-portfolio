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
