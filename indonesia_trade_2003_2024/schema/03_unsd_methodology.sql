CREATE TABLE indonesia_trade_2003_2024.unsd_methodology (
	global_code INTEGER,
	global_name TEXT,
	region_code INTEGER,
	region_name TEXT,
	sub_region_code INTEGER,
	sub_region_name TEXT,
	intermediate_region_code INTEGER,
	intermediate_region_name TEXT,
	country_name TEXT UNIQUE,
	M49_code INTEGER PRIMARY KEY,
	iso2_code TEXT,
	iso3_code TEXT,
	ldc TEXT,
	lldc TEXT,
	sids TEXT
);
