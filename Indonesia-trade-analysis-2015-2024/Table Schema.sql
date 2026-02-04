CREATE TABLE indonesia_trade_2003_2024.trade (
	reporter TEXT,
	year INTEGER,
	period TEXT,
	flow TEXT,
	partner_name TEXT,
	partner_code TEXT,
	commodity_code INTEGER,
	commodity_name TEXT,
	trade_value_usd DECIMAL
);

CREATE TABLE indonesia_trade_2003_2024.hs2022 (
	hs_section_code INTEGER,
	hs_section_name TEXT,
	hs2_code INTEGER,
	hs2_commodity_name TEXT
);

CREATE TABLE indonesia_trade_2003_2024.unsd_methodology (
	global_code INTEGER,
	global_name TEXT,
	region_code INTEGER,
	region_name TEXT,
	sub_region_code INTEGER,
	sub_region_name TEXT,
	intermediate_region_code INTEGER,
	intermediate_region_name TEXT,
	country_name TEXT,
	M49_code INTEGER,
	iso2_code TEXT,
	iso3_code TEXT,
	ldc TEXT,
	lldc TEXT,
	sids TEXT
);

CREATE TABLE indonesia_trade_2003_2024.helper (
	country_asean TEXT,
	country_unsd TEXT
);