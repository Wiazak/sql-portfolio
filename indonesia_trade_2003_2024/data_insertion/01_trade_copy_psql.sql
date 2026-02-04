\copy indonesia_trade_2003_2024.trade (
	reporter, 
	year, 
	period, 
	flow, 
	partner_name, 
	partner_code, 
	commodity_code, 
	commodity_name, 
	trade_value_usd) 
FROM 'XXX/ASEAN_IDN_HS2.csv' 
WITH (FORMAT csv, DELIMITER ';', HEADER true, ENCODING 'UTF8');
	