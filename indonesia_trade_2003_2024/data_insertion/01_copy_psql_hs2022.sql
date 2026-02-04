\copy indonesia_trade_2003_2024.hs2022 (
	hs_section_code, 
	hs_section_name, 
	hs2_code, 
	hs2_commodity_name
	) 
FROM 'XXX/HSSection_HS2_2022.csv' 
WITH (FORMAT csv, DELIMITER ';', HEADER true, ENCODING 'UTF8');