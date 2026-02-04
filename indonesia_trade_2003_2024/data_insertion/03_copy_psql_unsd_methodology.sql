\copy indonesia_trade_2003_2024.unsd_methodology (
	global_code, 
	global_name, 
	region_code, 
	region_name, 
	sub_region_code, 
	sub_region_name, 
	intermediate_region_code, 
	intermediate_region_name, 
	country_name, 
	M49_code, 
	iso2_code, 
	iso3_code, 
	ldc, 
	lldc, 
	sids
) 
FROM 'XXX/UNSD_Methodology.csv' 
WITH (FORMAT csv, DELIMITER ';', HEADER true, ENCODING 'UTF8');