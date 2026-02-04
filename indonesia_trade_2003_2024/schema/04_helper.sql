CREATE TABLE indonesia_trade_2003_2024.helper (
	country_asean TEXT,
	country_unsd TEXT,
	CONSTRAINT fk_unsd_methodolgy
		FOREIGN KEY (country_unsd)
		REFERENCES indonesia_trade_2003_2024.unsd_methodology(country_name)
);