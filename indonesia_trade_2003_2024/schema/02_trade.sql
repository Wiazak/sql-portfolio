CREATE TABLE indonesia_trade_2003_2024.trade (
	trade_id SERIAL PRIMARY KEY,
	reporter TEXT,
	year INTEGER,
	period TEXT,
	flow TEXT,
	partner_name TEXT,
	partner_code TEXT,
	commodity_code INTEGER,
	commodity_name TEXT,
	trade_value_usd DECIMAL,
	CONSTRAINT fk_hs2022 
		FOREIGN KEY(commodity_code)
		REFERENCES indonesia_trade_2003_2024.hs2022(hs2_code)
);
