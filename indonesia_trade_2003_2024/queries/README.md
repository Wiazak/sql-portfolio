## 1. Is Indonesia's trade over the time period concentrated among certain partners?
### Query
```SQL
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
```

### Result
| year | hhi_yearly | hhi_cateogry |
| ---------- | ---------- | ---------- |
|2003	|0.07709	|Highly Diversified|
|2004	|0.07674	|Highly Diversified|
|2005	|0.07698	|Highly Diversified|
|2006	|0.07329	|Highly Diversified|
|2007	|0.06505	|Highly Diversified|
|2008	|0.07327	|Highly Diversified|
|2009	|0.07186	|Highly Diversified|
|2010	|0.07493	|Highly Diversified|
|2011	|0.07188	|Highly Diversified|
|2012	|0.07159	|Highly Diversified|
|2013	|0.06998	|Highly Diversified|
|2014	|0.06639	|Highly Diversified|
|2015	|0.02357	|Highly Diversified|
|2016	|0.01989	|Highly Diversified|
|2017	|0.01954	|Highly Diversified|
|2018	|0.01959	|Highly Diversified|
|2019	|0.01915	|Highly Diversified|
|2020	|0.02035	|Highly Diversified|
|2021	|0.01855	|Highly Diversified|
|2022	|0.01866	|Highly Diversified|
|2023	|0.01803	|Highly Diversified|
|2024	|0.01845	|Highly Diversified|

### Insight
Indonesia’s trade partner concentration, measured using the Herfindahl–Hirschman Index (HHI), remains consistently below 0.15 throughout 2003–2024, indicating a highly diversified partner structure.
Notably, concentration declines significantly after 2015, suggesting an expansion or redistribution of trade across a broader set of partner countries.

## 2. Which of Indonesia's trade partners are considered main partners and non-main partners over the time period?
### Query
``` SQL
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
```

### Result
| year | partner_name | partner_yearly_share | partner_yearly_rank | partner_category |
| ---------- | ---------- | ---------- | ---------- | ---------- |
|2003	|Japan	|0,1912897	|1	|Main Partner|
|2003	|United States of America	|0,1080102	|2	|Main Partner|
|2003	|Singapore	|0,1024987	|3	|Main Partner|
|2003	|China	|0,0725177	|4	|Main Partner|
|2003	|Republic of Korea	|0,0627733	|5	|Main Partner|
|2003	|Malaysia	|0,037568	|6	|Main Partner|
|2003	|Australia	|0,0369027	|7	|Main Partner|
|2003	|Taiwan	|0,0333652	|8	|Main Partner|
|2003	|Thailand	|0,033194	|9	|Main Partner|
|2003	|Germany	|0,0278699	|10	|Main Partner|
|2003	|India	|0,0258328	|11	|Main Partner|
|2003	|Saudi Arabia	|0,0207335	|12	|Non-Main Partner|
|2003	|Netherlands (Kingdom of the)	|0,0189994	|13	|Non-Main Partner|
|2003	|United Kingdom of Great Britain and Northern Ireland	|0,0171591	|14	|Non-Main Partner|
|2003	|China, Hong Kong Special Administrative Region	|0,0150773	|15	|Non-Main Partner|
|2003	|Italy	|0,0125245	|16	|Non-Main Partner|
|2003	|Spain	|0,0122663	|17	|Non-Main Partner|
|2003	|Philippines	|0,0120934	|18	|Non-Main Partner|
|2003	|Nigeria	|0,0119892	|19	|Non-Main Partner|
|2003	|France	|0,0118644	|20	|Non-Main Partner|
|2003	|Belgium	|0,0117178	|21	|Non-Main Partner|
|2003	|Viet Nam	|0,0094799	|22	|Non-Main Partner|
|2003	|United Arab Emirates	|0,0093637	|23	|Non-Main Partner|
|2003	|Kuwait	|0,0081496	|24	|Non-Main Partner|
|2003	|Canada	|0,0075515	|25	|Non-Main Partner|
|2003	|Brazil	|0,0061794	|26	|Non-Main Partner|
|2003	|South Africa	|0,0041978	|27	|Non-Main Partner|
|2003	|Switzerland	|0,0036407	|28	|Non-Main Partner|
|2003	|Pakistan	|0,0033511	|29	|Non-Main Partner|
|2003	|Türkiye	|0,0033505	|30	|Non-Main Partner|
|2003	|New Zealand	|0,0033234	|31	|Non-Main Partner|
|2003	|Sweden	|0,0032375	|32	|Non-Main Partner|
|2003	|Iran (Islamic Republic of)	|0,0030254	|33	|Non-Main Partner|
|2003	|Bangladesh	|0,0029009	|34	|Non-Main Partner|
|2003	|Mexico	|0,0028856	|35	|Non-Main Partner|
|2003	|Ukraine	|0,0025773	|36	|Non-Main Partner|
|2003	|Algeria	|0,0024792	|37	|Non-Main Partner|
|2003	|Finland	|0,0023715	|38	|Non-Main Partner|
|2003	|Russian Federation	|0,0022522	|39	|Non-Main Partner|
|2003	|Egypt	|0,0021575	|40	|Non-Main Partner|
|2003	|Sri Lanka	|0,0020141	|41	|Non-Main Partner|
|2003	|Papua New Guinea	|0,0016327	|42	|Non-Main Partner|
|2003	|Brunei Darussalam	|0,0015808	|43	|Non-Main Partner|
|2003	|Denmark	|0,0014696	|44	|Non-Main Partner|
|2003	|Chile	|0,0013938	|45	|Non-Main Partner|
|2003	|Argentina	|0,0013705	|46	|Non-Main Partner|
|2003	|Jordan	|0,0012494	|47	|Non-Main Partner|
|2003	|Bulgaria	|0,0012047	|48	|Non-Main Partner|
|2003	|Greece	|0,0011949	|49	|Non-Main Partner|
|2003	|Poland	|0,0011813	|50	|Non-Main Partner|
|2003	|Hungary	|0,0011728	|51	|Non-Main Partner|
|2003	|Angola	|0,001164	|52	|Non-Main Partner|
|2003	|Ireland	|0,0011395	|53	|Non-Main Partner|
|2003	|Austria	|0,000988	|54	|Non-Main Partner|
|2003	|Norway	|0,0009055	|55	|Non-Main Partner|
|2003	|United Republic of Tanzania	|0,0008915	|56	|Non-Main Partner|
|2003	|Yemen	|0,0008759	|57	|Non-Main Partner|
|2003	|Cambodia	|0,0008724	|58	|Non-Main Partner|
|2003	|Kazakhstan	|0,000836	|59	|Non-Main Partner|
|2003	|Bahrain	|0,0006889	|60	|Non-Main Partner|
|2003	|Panama	|0,0006603	|61	|Non-Main Partner|
|2003	|Libya	|0,0006537	|62	|Non-Main Partner|
|2003	|Myanmar	|0,0006502	|63	|Non-Main Partner|
|2003	|Lebanon	|0,0006451	|64	|Non-Main Partner|
|2003	|Côte d’Ivoire	|0,0006436	|65	|Non-Main Partner|
|2003	|Portugal	|0,0005621	|66	|Non-Main Partner|
|2003	|Czechia	|0,0005354	|67	|Non-Main Partner|
|2003	|Sudan	|0,0005243	|68	|Non-Main Partner|
|2003	|Colombia	|0,0005118	|69	|Non-Main Partner|
|2003	|Syrian Arab Republic	|0,0005051	|70	|Non-Main Partner|
|2003	|Timor-Leste	|0,0004771	|71	|Non-Main Partner|
|2003	|Peru	|0,0004472	|72	|Non-Main Partner|
|2003	|Ghana	|0,0004022	|73	|Non-Main Partner|
|2003	|Kenya	|0,0003889	|74	|Non-Main Partner|
|2003	|Morocco	|0,000386	|75	|Non-Main Partner|
|2003	|Qatar	|0,0003727	|76	|Non-Main Partner|
|2003	|Mauritius	|0,0003471	|77	|Non-Main Partner|
|2003	|Romania	|0,0003143	|78	|Non-Main Partner|
|2003	|Benin	|0,0003133	|79	|Non-Main Partner|
|2003	|Slovenia	|0,0003108	|80	|Non-Main Partner|
|2003	|Togo	|0,0002886	|81	|Non-Main Partner|
|2003	|Mozambique	|0,0002884	|82	|Non-Main Partner|
|2003	|Venezuela (Bolivarian Republic of)	|0,0002675	|83	|Non-Main Partner|
|2003	|Ethiopia	|0,0002304	|84	|Non-Main Partner|
|2003	|Tunisia	|0,0002228	|85	|Non-Main Partner|
|2003	|American Samoa	|0,0002187	|86	|Non-Main Partner|
|2003	|Oman	|0,0002066	|87	|Non-Main Partner|
|2003	|Afghanistan	|0,0001957	|88	|Non-Main Partner|
|2003	|Cameroon	|0,0001865	|89	|Non-Main Partner|
|2003	|Fiji	|0,0001851	|90	|Non-Main Partner|
|2003	|Djibouti	|0,0001764	|91	|Non-Main Partner|
|2003	|Costa Rica	|0,0001761	|92	|Non-Main Partner|
|2003	|Puerto Rico	|0,0001758	|93	|Non-Main Partner|
|2003	|Guinea	|0,000175	|94	|Non-Main Partner|
|2003	|Senegal	|0,0001718	|95	|Non-Main Partner|
|2003	|Madagascar	|0,0001591	|96	|Non-Main Partner|
|2003	|Netherlands Antilles	|0,0001471	|97	|Non-Main Partner|
|2003	|Ecuador	|0,0001414	|98	|Non-Main Partner|
|2003	|Iraq	|0,0001331	|99	|Non-Main Partner|
|2003	|Congo	|0,0001302	|100	|Non-Main Partner|
|2003	|Lithuania	|0,0001267	|101	|Non-Main Partner|
|2003	|Luxembourg	|0,0001189	|102	|Non-Main Partner|
|2003	|Vanuatu	|0,0001181	|103	|Non-Main Partner|
|2003	|Mali	|0,0001176	|104	|Non-Main Partner|
|2003	|Cyprus	|0,0001156	|105	|Non-Main Partner|
|2003	|Maldives	|0,0001126	|106	|Non-Main Partner|
|2003	|Central African Republic	|0,0001063	|107	|Non-Main Partner|
|2003	|Réunion	|0,0001052	|108	|Non-Main Partner|
|2003	|Trinidad and Tobago	|0,0001034	|109	|Non-Main Partner|
|2003	|Mauritania	|0,0000984	|110	|Non-Main Partner|
|2003	|Malta	|0,0000969	|111	|Non-Main Partner|
|2003	|Croatia	|0,0000949	|112	|Non-Main Partner|
|2003	|Dominican Republic	|0,0000944	|113	|Non-Main Partner|
|2003	|New Caledonia	|0,0000903	|114	|Non-Main Partner|
|2003	|El Salvador	|0,0000896	|115	|Non-Main Partner|
|2003	|Zimbabwe	|0,0000878	|116	|Non-Main Partner|
|2003	|China, Macao Special Administrative Region	|0,0000864	|117	|Non-Main Partner|
|2003	|Georgia	|0,000086	|118	|Non-Main Partner|
|2003	|Guatemala	|0,0000841	|119	|Non-Main Partner|
|2003	|Zambia	|0,0000718	|120	|Non-Main Partner|
|2003	|Uganda	|0,0000672	|121	|Non-Main Partner|
|2003	|Uruguay	|0,0000666	|122	|Non-Main Partner|
|2003	|French Polynesia	|0,0000662	|123	|Non-Main Partner|
|2003	|Burkina Faso	|0,0000658	|124	|Non-Main Partner|
|2003	|Nepal	|0,0000552	|125	|Non-Main Partner|
|2003	|Gambia	|0,0000552	|126	|Non-Main Partner|
|2003	|Honduras	|0,0000549	|127	|Non-Main Partner|
|2003	|Cayman Islands	|0,000053	|128	|Non-Main Partner|
|2003	|Estonia	|0,00005	|129	|Non-Main Partner|
|2003	|Sierra Leone	|0,0000479	|130	|Non-Main Partner|
|2003	|Haiti	|0,0000474	|131	|Non-Main Partner|
|2003	|Uzbekistan	|0,0000448	|132	|Non-Main Partner|
|2003	|Cocos (Keeling) Islands	|0,0000435	|133	|Non-Main Partner|
|2003	|Christmas Island	|0,0000434	|134	|Non-Main Partner|
|2003	|Mongolia	|0,0000428	|135	|Non-Main Partner|
|2003	|Jamaica	|0,0000413	|136	|Non-Main Partner|
|2003	|United States Virgin Islands	|0,0000409	|137	|Non-Main Partner|
|2003	|Lao People's Democratic Republic	|0,0000407	|138	|Non-Main Partner|
|2003	|Seychelles	|0,0000406	|139	|Non-Main Partner|
|2003	|Eswatini	|0,0000398	|140	|Non-Main Partner|
|2003	|Serbia	|0,0000339	|141	|Non-Main Partner|
|2003	|Nicaragua	|0,0000309	|142	|Non-Main Partner|
|2003	|Latvia	|0,0000307	|143	|Non-Main Partner|
|2003	|Faroe Islands	|0,0000305	|144	|Non-Main Partner|
|2003	|Nauru	|0,0000295	|145	|Non-Main Partner|
|2003	|Liberia	|0,0000294	|146	|Non-Main Partner|
|2003	|Saint Helena	|0,0000291	|147	|Non-Main Partner|
|2003	|Antigua and Barbuda	|0,0000268	|148	|Non-Main Partner|
|2003	|Slovakia	|0,0000259	|149	|Non-Main Partner|
|2003	|Kyrgyzstan	|0,0000257	|150	|Non-Main Partner|
|2003	|Democratic People's Republic of Korea	|0,0000257	|151	|Non-Main Partner|
|2003	|Solomon Islands	|0,0000257	|152	|Non-Main Partner|
|2003	|Andorra	|0,0000253	|153	|Non-Main Partner|
|2003	|Suriname	|0,0000248	|154	|Non-Main Partner|
|2003	|Eritrea	|0,0000239	|155	|Non-Main Partner|
|2003	|Paraguay	|0,0000237	|156	|Non-Main Partner|
|2003	|Iceland	|0,0000226	|157	|Non-Main Partner|
|2003	|Gabon	|0,0000218	|158	|Non-Main Partner|
|2003	|Cuba	|0,0000197	|159	|Non-Main Partner|
|2003	|Guam	|0,0000172	|160	|Non-Main Partner|
|2003	|Belarus	|0,0000163	|161	|Non-Main Partner|
|2003	|Lesotho	|0,000016	|162	|Non-Main Partner|
|2003	|Cook Islands	|0,0000153	|163	|Non-Main Partner|
|2003	|Barbados	|0,000015	|164	|Non-Main Partner|
|2003	|Monaco	|0,0000141	|165	|Non-Main Partner|
|2003	|Norfolk Island	|0,000014	|166	|Non-Main Partner|
|2003	|Somalia	|0,0000137	|167	|Non-Main Partner|
|2003	|British Virgin Islands	|0,0000136	|168	|Non-Main Partner|
|2003	|Namibia	|0,0000135	|169	|Non-Main Partner|
|2003	|Tajikistan	|0,0000127	|170	|Non-Main Partner|
|2003	|French Guiana	|0,0000125	|171	|Non-Main Partner|
|2003	|Comoros	|0,0000123	|172	|Non-Main Partner|
|2003	|Montserrat	|0,0000122	|173	|Non-Main Partner|
|2003	|Bolivia (Plurinational State of)	|0,0000104	|174	|Non-Main Partner|
|2003	|Tonga	|0,0000101	|175	|Non-Main Partner|
|2003	|Chad	|0,0000099	|176	|Non-Main Partner|
|2003	|Turkmenistan	|0,0000098	|177	|Non-Main Partner|
|2003	|Guyana	|0,0000097	|178	|Non-Main Partner|
|2003	|Bermuda	|0,0000087	|179	|Non-Main Partner|
|2003	|Belize	|0,0000086	|180	|Non-Main Partner|
|2003	|Guadeloupe	|0,0000082	|181	|Non-Main Partner|
|2003	|Burundi	|0,000008	|182	|Non-Main Partner|
|2003	|Albania	|0,0000079	|183	|Non-Main Partner|
|2003	|Cabo Verde	|0,0000077	|184	|Non-Main Partner|
|2003	|Northern Mariana Islands	|0,0000076	|185	|Non-Main Partner|
|2003	|Dominica	|0,0000075	|186	|Non-Main Partner|
|2003	|Equatorial Guinea	|0,0000068	|187	|Non-Main Partner|
|2003	|Martinique	|0,0000068	|188	|Non-Main Partner|
|2003	|San Marino	|0,0000062	|189	|Non-Main Partner|
|2003	|Aruba	|0,0000062	|190	|Non-Main Partner|
|2003	|Bosnia and Herzegovina	|0,0000062	|191	|Non-Main Partner|
|2003	|Micronesia (Federated States of)	|0,0000057	|192	|Non-Main Partner|
|2003	|Bahamas	|0,0000056	|193	|Non-Main Partner|
|2003	|Azerbaijan	|0,0000056	|194	|Non-Main Partner|
|2003	|Botswana	|0,0000054	|195	|Non-Main Partner|
|2003	|Palau	|0,0000046	|196	|Non-Main Partner|
|2003	|Turks and Caicos Islands	|0,000004	|197	|Non-Main Partner|
|2003	|Anguilla	|0,0000034	|198	|Non-Main Partner|
|2003	|Armenia	|0,0000033	|199	|Non-Main Partner|
|2003	|Saint Lucia	|0,0000029	|200	|Non-Main Partner|
|2003	|Marshall Islands	|0,0000029	|201	|Non-Main Partner|
|2003	|North Macedonia	|0,0000028	|202	|Non-Main Partner|
|2003	|Grenada	|0,0000024	|203	|Non-Main Partner|
|2003	|Niue	|0,0000023	|204	|Non-Main Partner|
|2003	|Liechtenstein	|0,0000021	|205	|Non-Main Partner|
|2003	|Republic of Moldova	|0,0000018	|206	|Non-Main Partner|
|2003	|Kiribati	|0,0000016	|207	|Non-Main Partner|
|2003	|Greenland	|0,0000012	|208	|Non-Main Partner|
|2003	|Falkland Islands (Malvinas)	|0,0000011	|209	|Non-Main Partner|
|2003	|Bhutan	|0,0000008	|210	|Non-Main Partner|
|2003	|Wallis and Futuna Islands	|0,0000006	|211	|Non-Main Partner|
|2003	|Gibraltar	|0,0000004	|212	|Non-Main Partner|
|2003	|Tuvalu	|0,0000003	|213	|Non-Main Partner|
|2003	|Guinea-Bissau	|0,0000003	|214	|Non-Main Partner|

### Insight
Across the observed period, Indonesia’s trade is consistently concentrated among a relatively small group of partners. A limited number of countries account for more than 2.5% of total annual trade, indicating that Indonesia’s external trade relationships are structurally partner-dependent rather than evenly distributed. A 2.5% threshold was chosen to identify structurally significant trade partners while excluding minor trading relationships that contribute marginally to total trade value.

## 3. Which region dominates Indonesia's trade over the time period?
### Query
``` SQL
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
```
### Result
|year	|region_name	|region_yearly_share	|region_yearly_rank|
| ---------- | ---------- | ---------- | ---------- |
|2003	|Asia	|0,625170472424953	|1|
|2003	|Europe	|0,138173485251071	|2|
|2003	|Americas	|0,130712831065926	|3|
|2003	|Oceania	|0,0427617622502142	|4|
|2003	|	|0,0335123051973286	|5|
|2003	|Africa	|0,029669143810506	|6|
|2004	|Asia	|0,638389900181421	|1|
|2004	|Europe	|0,129589772691452	|2|
|2004	|Americas	|0,129342748435345	|3|
|2004	|Oceania	|0,0400252672609237	|4|
|2004	|	|0,0352996480221811	|5|
|2004	|Africa	|0,0273526634086754	|6|
|2005	|Asia	|0,670520504466356	|1|
|2005	|Americas	|0,121694543107711	|2|
|2005	|Europe	|0,121487946169766	|3|
|2005	|Oceania	|0,038345115989419	|4|
|2005	|	|0,0269167928427566	|5|
|2005	|Africa	|0,02103509742399	|6|
|2006	|Asia	|0,668699677695858	|1|
|2006	|Europe	|0,12406357925896	|2|
|2006	|Americas	|0,120552272418263	|3|
|2006	|Oceania	|0,0418115401654267	|4|
|2006	|	|0,0252219508579842	|5|
|2006	|Africa	|0,0196509796035067	|6|
|2007	|Asia	|0,649517590412392	|1|
|2007	|Europe	|0,130260058781694	|2|
|2007	|Americas	|0,129986922825178	|3|
|2007	|Oceania	|0,0443728791788806	|4|
|2007	|Africa	|0,0232300153735779	|5|
|2007	|	|0,0226325334282756	|6|
|2008	|Asia	|0,699041075843727	|1|
|2008	|Europe	|0,114702697550684	|2|
|2008	|Americas	|0,106863365642585	|3|
|2008	|Oceania	|0,0360794763001525	|4|
|2008	|	|0,0225992920876235	|5|
|2008	|Africa	|0,020714092575226	|6|
|2009	|Asia	|0,704197473940384	|1|
|2009	|Europe	|0,118930841720528	|2|
|2009	|Americas	|0,115373231482326	|3|
|2009	|Oceania	|0,0384351995803166	|4|
|2009	|Africa	|0,0230205316810196	|5|
|2009	|	|4,27215954240882E-05	|6|
|2010	|Asia	|0,717631985510343	|1|
|2010	|Americas	|0,103396033594345	|2|
|2010	|Europe	|0,0985364820923902	|3|
|2010	|Oceania	|0,033159255513707	|4|
|2010	|	|0,0268559401939191	|5|
|2010	|Africa	|0,0204203030952949	|6|
|2011	|Asia	|0,711075102590708	|1|
|2011	|Americas	|0,102029757652283	|2|
|2011	|Europe	|0,100167406270857	|3|
|2011	|Oceania	|0,0327719935774591	|4|
|2011	|	|0,0285440586803093	|5|
|2011	|Africa	|0,025411681228382	|6|
|2012	|Asia	|0,712333962144716	|1|
|2012	|Europe	|0,0994260929897254	|2|
|2012	|Americas	|0,098853141393632	|3|
|2012	|Oceania	|0,0307812567449797	|4|
|2012	|Africa	|0,0299208826246721	|5|
|2012	|	|0,0286846641022741	|6|
|2013	|Asia	|0,713644286292017	|1|
|2013	|Americas	|0,0991717146044928	|2|
|2013	|Europe	|0,0988451836365509	|3|
|2013	|Africa	|0,0302292921696379	|4|
|2013	|Oceania	|0,0300524602851732	|5|
|2013	|	|0,0280570630121278	|6|
|2014	|Asia	|0,705485882801136	|1|
|2014	|Americas	|0,1012572495596	|2|
|2014	|Europe	|0,0967389237554144	|3|
|2014	|Oceania	|0,0346070228119318	|4|
|2014	|Africa	|0,0331297554892792	|5|
|2014	|	|0,0287811655826376	|6|
|2015	|Asia	|0,494145689267879	|1|
|2015	|Europe	|0,243653317524099	|2|
|2015	|Americas	|0,101079927411152	|3|
|2015	|Oceania	|0,0662728714957473	|4|
|2015	|Africa	|0,06330650593365	|5|
|2015	|	|0,0315416883674718	|6|
|2016	|Asia	|0,484833516777219	|1|
|2016	|Europe	|0,232173857807544	|2|
|2016	|Americas	|0,116853787826138	|3|
|2016	|Africa	|0,0788180466466045	|4|
|2016	|Oceania	|0,0604081540373112	|5|
|2016	|	|0,0269126369051816	|6|
|2017	|Asia	|0,467562535046991	|1|
|2017	|Europe	|0,249530582950599	|2|
|2017	|Americas	|0,126226127998692	|3|
|2017	|Africa	|0,0745001427405634	|4|
|2017	|Oceania	|0,057299250227825	|5|
|2017	|	|0,0248813610353277	|6|
|2018	|Asia	|0,473846266639168	|1|
|2018	|Europe	|0,243182347929201	|2|
|2018	|Americas	|0,121892890680091	|3|
|2018	|Africa	|0,0728151961593622	|4|
|2018	|Oceania	|0,0628356790259384	|5|
|2018	|	|0,025427619566238	|6|
|2019	|Asia	|0,478579444150943	|1|
|2019	|Europe	|0,243062113269832	|2|
|2019	|Americas	|0,115772524916976	|3|
|2019	|Africa	|0,0762850289936507	|4|
|2019	|Oceania	|0,062337501501174	|5|
|2019	|	|0,0239633871674231	|6|
|2020	|Asia	|0,481591708007342	|1|
|2020	|Europe	|0,237648282873176	|2|
|2020	|Americas	|0,120572845365318	|3|
|2020	|Africa	|0,0728798275573426	|4|
|2020	|Oceania	|0,0620220554013107	|5|
|2020	|	|0,0252852807955098	|6|
|2021	|Asia	|0,459305568479502	|1|
|2021	|Europe	|0,248232356156128	|2|
|2021	|Americas	|0,122098850391893	|3|
|2021	|Africa	|0,0894664303042042	|4|
|2021	|Oceania	|0,0569405725158228	|5|
|2021	|	|0,0239562221524483	|6|
|2022	|Asia	|0,455224415023609	|1|
|2022	|Europe	|0,246844527561044	|2|
|2022	|Americas	|0,130974234698037	|3|
|2022	|Africa	|0,0847264402068484	|4|
|2022	|Oceania	|0,0566183811440092	|5|
|2022	|	|0,0256120013664512	|6|
|2023	|Asia	|0,458260223916749	|1|
|2023	|Europe	|0,235135910710389	|2|
|2023	|Americas	|0,131209268995528	|3|
|2023	|Africa	|0,0898682092931309	|4|
|2023	|Oceania	|0,061739660883422	|5|
|2023	|	|0,0237867262007795	|6|
|2024	|Asia	|0,461483942332695	|1|
|2024	|Europe	|0,239517467518691	|2|
|2024	|Americas	|0,126325684661493	|3|
|2024	|Africa	|0,0878845568441093	|4|
|2024	|Oceania	|0,0579494038182774	|5|
|2024	|	|0,0268389448247334	|6|

### Insight
Indonesia’s trade is structurally dominated by Asia throughout 2003–2024. While Asia’s share declines significantly after 2014, falling from above 65% to around 47%, it remains the largest trading region. The post-2014 period shows increasing regional diversification, with Europe’s share doubling and Africa’s share rising steadily. However, trade remains concentrated in Asia and Europe combined, which account for over 70% of total trade in recent years.

## 4. Is Indonesia's trade concentrated across product sectors (HS Sections)?
### Query
``` SQL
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
```
### Result
| hhi_section | hhi_category |
| ---------- | ---------- |
|0.0717135482182448362135244180019394571985| Highly Diversified |
### Insight
Indonesia’s trade across HS Sections over the 2003–2024 period exhibits a low concentration level (HHI = 0.072), indicating that trade value is relatively distributed across multiple product sectors rather than dominated by a small number of sections.

## 5. Is Indonesia's trade more concentrated at the product sector level (HS Sections) or at the product level (HS2 Codes)?
### Query
``` SQL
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
```
### Result
|year	|section_yearly_hhi	|section_hhi_category	|hs2_yearly_hhi	|hs2_hhi_category|
| ---------- | ---------- | ---------- | ---------- | ---------- |
|2003	|0,129800371180301	|Highly Diversified	|0.085930810540793264307406876876195350441605266893	|Highly Diversified|
|2004	|0,134113407140662	|Highly Diversified	|0.090957828661398200896794542372437471538320075616	|Highly Diversified|
|2005	|0,154749106815655	|Moderate Concentration	|0.107444932186398123561706017564064865076759051414	|Highly Diversified|
|2006	|0,151864459079822	|Moderate Concentration	|0.103333023817322894695276311412969467413678643839	|Highly Diversified|
|2007	|0,11698014362388	|Highly Diversified	|0.064973675227946542927082661902753084254513299633	|Highly Diversified|
|2008	|0,141876155292075	|Highly Diversified	|0.096821636332810976673926873575933418053591927784	|Highly Diversified|
|2009	|0,135139368810897	|Highly Diversified	|0.084664279091441977006011750294249629822625877498	|Highly Diversified|
|2010	|0,139210931716353	|Highly Diversified	|0.090388199366552536504688149343972316391665994501	|Highly Diversified|
|2011	|0,149241856932104	|Highly Diversified	|0.106533530417606364585815226950530746054178706173	|Highly Diversified|
|2012	|0,142966159691667	|Highly Diversified	|0.102367023458552304328788621505733142858226803637	|Highly Diversified|
|2013	|0,14518744783396	|Highly Diversified	|0.102161298531768835087116649931406589115082873630	|Highly Diversified|
|2014	|0,133157252808267	|Highly Diversified	|0.096758897146258707775155237963576328026148870222	|Highly Diversified|
|2015	|0,0698132546537653	|Highly Diversified	|0.020982462639101932128118960768590037993176105616	|Highly Diversified|
|2016	|0,077645592855429	|Highly Diversified	|0.019273317467598742953274039976346766632189216942	|Highly Diversified|
|2017	|0,0735813144659806	|Highly Diversified	|0.019520717778535656222018746609042386680076430143	|Highly Diversified|
|2018	|0,0739905599449426	|Highly Diversified	|0.019350249022635351742035521943942346998456998339	|Highly Diversified|
|2019	|0,0731577494698213	|Highly Diversified	|0.019073198917786518991179526089090093209164929050	|Highly Diversified|
|2020	|0,0732745851354579	|Highly Diversified	|0.018735125915560019620966489638665175135324740818	|Highly Diversified|
|2021	|0,0731750004213432	|Highly Diversified	|0.019668053176881043399656171338934109105926278740	|Highly Diversified|
|2022	|0,0713028910862331	|Highly Diversified	|0.018499182081681660426598969369229092711873281814	|Highly Diversified|
|2023	|0,0714892140062368	|Highly Diversified	|0.019757453450908104381812235765050297170307049901	|Highly Diversified|
|2024	|0,0718577346429243	|Highly Diversified	|0.018768955236569291377642866300415107759055803161	|Highly Diversified|

### Insight
Across the 2003–2024 period, Indonesia’s trade concentration is consistently higher at the HS Section level than at the HS2 product level. This indicates that while trade may rely relatively more on certain broad sectors, diversification occurs within those sectors across multiple detailed product categories.

## 6. Is Indonesia dependent on imports for certain product sectors (HS Sections) or products (HS2 Codes)?
### Query for Product Sectors
``` SQL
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
```
### Result or Product Sectors
|hs_section_code	|hs_section_name	|section_import	|section_export	|section_trade_balance|
| ---------- | ---------- | ---------- | ---------- | ---------- |
|11	|Textiles And Textile Articles	|144910358749	|9961453247895	|9816542889146|
|6	|Products Of The Chemical Or Allied Industries	|322369479063	|8744288322295	|8421918843232|
|4	|Prepared Foodstuffs; Beverages, Spirits And Vinegar; Tobacco And Manufactured Tobacco Substitutes; Products, Whether Or Not Containing Nicotine, Intended For Inhalation Without Combustion; Other Nicotine Containing Products Intended For The Intake Of Nicotine Into The Human Body	|141524429514	|7333341212836	|7191816783322|
|15	|Base Metals And Articles Of Base Metal	|324835165945	|5973187326948	|5648352161003|
|16	|Machinery And Mechanical Appliances; Electrical Equipment; Parts Thereof; Sound Recorders And Reproducers, Television Image And Sound Recorders And Reproducers, And Parts And Accessories Of Such Articles	|796865128028	|5369473475350	|4572608347322|
|7	|Plastics And Articles Thereof; Rubber And Articles Thereof	|176072213704	|4576055224916	|4399983011212|
|2	|Vegetable Products	|143312358997	|4335004538442	|4191692179445|
|20	|Miscellaneous Manufactured Articles	|30524253368	|3874723359188	|3844199105820|
|10	|Pulp Of Wood Or Of Other Fibrous Cellulosic Material; Recovered (Waste And Scrap) Paper Or Paperboard; Paper And Paperboard And Articles Thereof	|59556101320	|3754817818581	|3695261717261|
|17	|Vehicles, Aircraft, Vessels And Associated Transport Equipment	|191433052973	|3395691964666	|3204258911693|
|3	|Animal, Vegetable Or Microbial Fats And Oils And Their Cleavage Products; Prepared Edible Fats; Animal Or Vegetable Waxes	|4194912974	|2904148131156	|2899953218182|
|13	|Articles Of Stone, Plaster, Cement, Asbestos, Mica Or Similar Materials; Ceramic Products; Glass And Glassware	|22140864619	|2489081349091	|2466940484472|
|12	|Footwear, Headgear, Umbrellas, Sun Umbrellas, Walking-Sticks, Seat-Sticks, Whips, Riding-Crops And Parts Thereof; Prepared Feathers And Articles Made Therewith; Artificial Flowers; Articles Of Human Hair	|11580518433	|2322315437492	|2310734919059|
|9	|Wood And Articles Of Wood; Wood Charcoal; Cork And Articles Of Cork; Manufactures Of Straw, Of Esparto Or Of Other Plaiting Materials; Basketware And Wickerwork	|8273410244	|2308010375095	|2299736964851|
|1	|Live Animals; Animal Products	|47878894673	|1908827136044	|1860948241371|
|18	|Optical, Photographic, Cinematographic, Measuring, Checking, Precision, Medical Or Surgical Instruments And Apparatus; Clocks And Watches; Musical Instruments; Parts And Accessories Thereof	|50616305690	|1804610445817	|1753994140127|
|5	|Mineral Products	|649762254878	|2398926091525	|1749163836647|
|8	|Raw Hides And Skins, Leather, Furskins And Articles Thereof; Saddlery And Harness; Travel Goods, Handbags And Similar Containers; Articles Of Animal Gut (Other Than Silk-Worm Gut)	|13367902394	|1244890000672	|1231522098278|
|14	|Natural Or Cultured Pearls, Precious Or Semi-Precious Stones, Precious Metals, Metals Clad With Precious Metal And Articles Thereof; Imitation Jewellery; Coin	|23895296837	|795192185727	|771296888890|
|22	|Other Products	|15149342257	|261032839904	|245883497647|
|21	|Works Of Art, Collectors' Pieces And Antiques	|88850231	|53177932847	|53089082616|
|19	|Arms And Ammunition; Parts And Accessories Thereof	|4251750665	|19984169839	|15732419174|


### Query for Products
``` SQL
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
```
### Result for Products
|hs_section_code	|hs_section_name	|hs2_code	|hs2_commodity_name	|hs2_import	|hs2_export	|hs2_trade_balance|
| ---------- | ---------- | ---------- | ---------- | ---------- | ---------- | ---------- |
|10	|Pulp Of Wood Or Of Other Fibrous Cellulosic Material; Recovered (Waste And Scrap) Paper Or Paperboard; Paper And Paperboard And Articles Thereof	|48	|Paper and paperboard; articles of paper pulp, of paper or of paperboard.	|25660169073	|3063727710849	|3038067541776|
|3	|Animal, Vegetable Or Microbial Fats And Oils And Their Cleavage Products; Prepared Edible Fats; Animal Or Vegetable Waxes	|15	|Animal, vegetable or microbial fats and oils and their cleavage products; prepared edible fats; animal or vegetable waxes.	|4194912974	|2904148131156	|2899953218182|
|7	|Plastics And Articles Thereof; Rubber And Articles Thereof	|40	|Rubber and articles thereof.	|38751181350	|2753270383059	|2714519201709|
|17	|Vehicles, Aircraft, Vessels And Associated Transport Equipment	|87	|Vehicles other than railway or tramway rolling-stock, and parts and accessories thereof.	|132831458801	|2602162060504	|2469330601703|
|16	|Machinery And Mechanical Appliances; Electrical Equipment; Parts Thereof; Sound Recorders And Reproducers, Television Image And Sound Recorders And Reproducers, And Parts And Accessories Of Such Articles	|85	|Electrical machinery and equipment and parts thereof; sound recorders and reproducers, television image and sound recorders and reproducers, and parts and accessories of such articles.	|336845848680	|2709292496035	|2372446647355|
|16	|Machinery And Mechanical Appliances; Electrical Equipment; Parts Thereof; Sound Recorders And Reproducers, Television Image And Sound Recorders And Reproducers, And Parts And Accessories Of Such Articles	|84	|Nuclear reactors, boilers, machinery and mechanical appliances; parts thereof.	|460019279348	|2660180979315	|2200161699967|
|20	|Miscellaneous Manufactured Articles	|94	|Furniture; bedding, mattresses, mattress supports, cushions and similar stuffed furnishings; luminaires and lighting fittings, not elsewhere specified or included; illuminated signs, illuminated name-plates and the like; prefabricated buildings.	|15975285796	|1964939259611	|1948963973815|
|11	|Textiles And Textile Articles	|62	|Articles of apparel and clothing accessories, not knitted or crocheted.	|4530494256	|1837223811480	|1832693317224|
|9	|Wood And Articles Of Wood; Wood Charcoal; Cork And Articles Of Cork; Manufactures Of Straw, Of Esparto Or Of Other Plaiting Materials; Basketware And Wickerwork	|44	|Wood and articles of wood; wood charcoal.	|8150721724	|1820758101884	|1812607380160|
|11	|Textiles And Textile Articles	|61	|Articles of apparel and clothing accessories, knitted or crocheted.	|4041016573	|1689848749130	|1685807732557|
|7	|Plastics And Articles Thereof; Rubber And Articles Thereof	|39	|Plastics and articles thereof.	|137321032354	|1822784841857	|1685463809503|
|12	|Footwear, Headgear, Umbrellas, Sun Umbrellas, Walking-Sticks, Seat-Sticks, Whips, Riding-Crops And Parts Thereof; Prepared Feathers And Articles Made Therewith; Artificial Flowers; Articles Of Human Hair	|64	|Footwear, gaiters and the like; parts of such articles.	|9888109405	|1679927774615	|1670039665210|
|6	|Products Of The Chemical Or Allied Industries	|34	|Soap, organic surface-active agents, washing preparations, lubricating preparations, artificial waxes, prepared waxes, polishing or scouring preparations, candles and similar articles, modelling pastes, “dental waxes” and dental preparations with a basis of plaster.	|10845162141	|1625422057608	|1614576895467|
|15	|Base Metals And Articles Of Base Metal	|73	|Articles of iron or steel.	|68172967165	|1494173926170	|1426000959005|
|11	|Textiles And Textile Articles	|55	|Man-made staple fibres.	|20333597368	|1361984706819	|1341651109451|
|6	|Products Of The Chemical Or Allied Industries	|38	|Miscellaneous chemical products.	|43490606129	|1361072255425	|1317581649296|
|6	|Products Of The Chemical Or Allied Industries	|33	|Essential oils and resinoids; perfumery, cosmetic or toilet preparations.	|19378302953	|1311519692045	|1292141389092|
|2	|Vegetable Products	|9	|Coffee, tea, maté and spices.	|4753871262	|1279419831861	|1274665960599|
|1	|Live Animals; Animal Products	|3	|Fish and crustaceans, molluscs and other aquatic invertebrates.	|4682629811	|1182283473559	|1177600843748|
|15	|Base Metals And Articles Of Base Metal	|72	|Iron and steel.	|165780721294	|1321136576485	|1155355855191|
|11	|Textiles And Textile Articles	|54	|Man-made filaments; strip and the like of man-made textile materials.	|24101841785	|1167671744814	|1143569903029|
|4	|Prepared Foodstuffs; Beverages, Spirits And Vinegar; Tobacco And Manufactured Tobacco Substitutes; Products, Whether Or Not Containing Nicotine, Intended For Inhalation Without Combustion; Other Nicotine Containing Products Intended For The Intake Of Nicotine Into The Human Body	|19	|Preparations of cereals, flour, starch or milk; pastrycooks' products.	|6250610623	|1128121180863	|1121870570240|
|6	|Products Of The Chemical Or Allied Industries	|29	|Organic chemicals.	|119809316228	|1227642203795	|1107832887567|
|4	|Prepared Foodstuffs; Beverages, Spirits And Vinegar; Tobacco And Manufactured Tobacco Substitutes; Products, Whether Or Not Containing Nicotine, Intended For Inhalation Without Combustion; Other Nicotine Containing Products Intended For The Intake Of Nicotine Into The Human Body	|21	|Miscellaneous edible preparations.	|13975895923	|1096572614729	|1082596718806|
|18	|Optical, Photographic, Cinematographic, Measuring, Checking, Precision, Medical Or Surgical Instruments And Apparatus; Clocks And Watches; Musical Instruments; Parts And Accessories Thereof	|90	|Optical, photographic, cinematographic, measuring, checking, precision, medical or surgical instruments and apparatus; parts and accessories thereof.	|45186707996	|1041183029019	|995996321023|
|2	|Vegetable Products	|8	|Edible fruit and nuts; peel of citrus fruit or melons.	|19119725770	|997129006257	|978009280487|
|20	|Miscellaneous Manufactured Articles	|95	|Toys, games and sports requisites; parts and accessories thereof.	|5433315721	|977452041646	|972018725925|
|4	|Prepared Foodstuffs; Beverages, Spirits And Vinegar; Tobacco And Manufactured Tobacco Substitutes; Products, Whether Or Not Containing Nicotine, Intended For Inhalation Without Combustion; Other Nicotine Containing Products Intended For The Intake Of Nicotine Into The Human Body	|24	|Tobacco and manufactured tobacco substitutes; products, whether or not containing nicotine, intended for inhalation without combustion; other nicotine containing products intended for the intake of nicotine into the human body.	|12461976640	|950496834214	|938034857574|
|20	|Miscellaneous Manufactured Articles	|96	|Miscellaneous manufactured articles.	|9115651851	|932332057931	|923216406080|
|8	|Raw Hides And Skins, Leather, Furskins And Articles Thereof; Saddlery And Harness; Travel Goods, Handbags And Similar Containers; Articles Of Animal Gut (Other Than Silk-Worm Gut)	|42	|Articles of leather; saddlery and harness; travel goods, handbags and similar containers; articles of animal gut (other than silk-worm gut).	|5041393523	|923145007706	|918103614183|
|13	|Articles Of Stone, Plaster, Cement, Asbestos, Mica Or Similar Materials; Ceramic Products; Glass And Glassware	|70	|Glass and glassware.	|6953522921	|911001030476	|904047507555|
|6	|Products Of The Chemical Or Allied Industries	|32	|Tanning or dyeing extracts; tannins and their derivatives; dyes, pigments and other colouring matter; paints and varnishes; putty and other mastics; inks.	|24398173422	|927092702232	|902694528810|
|5	|Mineral Products	|27	|Mineral fuels, mineral oils and products of their distillation; bituminous substances; mineral waxes.	|613565062242	|1514476144372	|900911082130|
|6	|Products Of The Chemical Or Allied Industries	|30	|Pharmaceutical products.	|19009007319	|893489361220	|874480353901|
|11	|Textiles And Textile Articles	|52	|Cotton.	|39580441169	|913154199414	|873573758245|
|4	|Prepared Foodstuffs; Beverages, Spirits And Vinegar; Tobacco And Manufactured Tobacco Substitutes; Products, Whether Or Not Containing Nicotine, Intended For Inhalation Without Combustion; Other Nicotine Containing Products Intended For The Intake Of Nicotine Into The Human Body	|18	|Cocoa and cocoa preparations.	|9249974277	|859928913270	|850678938993|
|13	|Articles Of Stone, Plaster, Cement, Asbestos, Mica Or Similar Materials; Ceramic Products; Glass And Glassware	|69	|Ceramic products.	|8389974369	|816827986849	|808438012480|
|11	|Textiles And Textile Articles	|63	|Other made up textile articles; sets; worn clothing and worn textile articles; rags.	|2237146939	|798753762519	|796516615580|
|14	|Natural Or Cultured Pearls, Precious Or Semi-Precious Stones, Precious Metals, Metals Clad With Precious Metal And Articles Thereof; Imitation Jewellery; Coin	|71	|Natural or cultured pearls, precious or semi-precious stones, precious metals, metals clad with precious metal and articles thereof; imitation jewellery; coin.	|23895296837	|795192185727	|771296888890|
|4	|Prepared Foodstuffs; Beverages, Spirits And Vinegar; Tobacco And Manufactured Tobacco Substitutes; Products, Whether Or Not Containing Nicotine, Intended For Inhalation Without Combustion; Other Nicotine Containing Products Intended For The Intake Of Nicotine Into The Human Body	|16	|Preparations of meat, of fish, of crustaceans, molluscs or other aquatic invertebrates, or of insects.	|771498435	|770536236446	|769764738011|
|13	|Articles Of Stone, Plaster, Cement, Asbestos, Mica Or Similar Materials; Ceramic Products; Glass And Glassware	|68	|Articles of stone, plaster, cement, asbestos, mica or similar materials.	|6797367329	|761252331766	|754454964437|
|15	|Base Metals And Articles Of Base Metal	|76	|Aluminium and articles thereof.	|32332024706	|771660156440	|739328131734|
|4	|Prepared Foodstuffs; Beverages, Spirits And Vinegar; Tobacco And Manufactured Tobacco Substitutes; Products, Whether Or Not Containing Nicotine, Intended For Inhalation Without Combustion; Other Nicotine Containing Products Intended For The Intake Of Nicotine Into The Human Body	|17	|Sugars and sugar confectionery.	|38817634356	|768499640723	|729682006367|
|11	|Textiles And Textile Articles	|56	|Wadding, felt and nonwovens; special yarns; twine, cordage, ropes and cables and articles thereof.	|7796389080	|674977212934	|667180823854|
|4	|Prepared Foodstuffs; Beverages, Spirits And Vinegar; Tobacco And Manufactured Tobacco Substitutes; Products, Whether Or Not Containing Nicotine, Intended For Inhalation Without Combustion; Other Nicotine Containing Products Intended For The Intake Of Nicotine Into The Human Body	|20	|Preparations of vegetables, fruit, nuts or other parts of plants.	|3238496046	|654496104471	|651257608425|
|15	|Base Metals And Articles Of Base Metal	|83	|Miscellaneous articles of base metal.	|12338621815	|621483409350	|609144787535|
|6	|Products Of The Chemical Or Allied Industries	|28	|Inorganic chemicals; organic or inorganic compounds of precious metals, of rare-earth metals, of radioactive elements or of isotopes.	|36999342643	|634763777232	|597764434589|
|18	|Optical, Photographic, Cinematographic, Measuring, Checking, Precision, Medical Or Surgical Instruments And Apparatus; Clocks And Watches; Musical Instruments; Parts And Accessories Thereof	|92	|Musical instruments; parts and accessories of such articles.	|2832286056	|583023003084	|580190717028|
|2	|Vegetable Products	|13	|Lac; gums, resins and other vegetable saps and extracts.	|1424421563	|566791469043	|565367047480|
|15	|Base Metals And Articles Of Base Metal	|74	|Copper and articles thereof.	|22928137902	|561247403554	|538319265652|
|4	|Prepared Foodstuffs; Beverages, Spirits And Vinegar; Tobacco And Manufactured Tobacco Substitutes; Products, Whether Or Not Containing Nicotine, Intended For Inhalation Without Combustion; Other Nicotine Containing Products Intended For The Intake Of Nicotine Into The Human Body	|23	|Residues and waste from the food industries; prepared animal fodder.	|54492853646	|583619038177	|529126184531|
|4	|Prepared Foodstuffs; Beverages, Spirits And Vinegar; Tobacco And Manufactured Tobacco Substitutes; Products, Whether Or Not Containing Nicotine, Intended For Inhalation Without Combustion; Other Nicotine Containing Products Intended For The Intake Of Nicotine Into The Human Body	|22	|Beverages, spirits and vinegar.	|2265489568	|521070649943	|518805160375|
|11	|Textiles And Textile Articles	|60	|Knitted or crocheted fabrics.	|23284859806	|527803365709	|504518505903|
|9	|Wood And Articles Of Wood; Wood Charcoal; Cork And Articles Of Cork; Manufactures Of Straw, Of Esparto Or Of Other Plaiting Materials; Basketware And Wickerwork	|46	|Manufactures of straw, of esparto or of other plaiting materials; basketware and wickerwork.	|28116371	|486386683078	|486358566707|
|2	|Vegetable Products	|12	|Oil seeds and oleaginous fruits; miscellaneous grains, seeds and fruit; industrial or medicinal plants; straw and fodder.	|27632561573	|478584898352	|450952336779|
|5	|Mineral Products	|25	|Salt; sulphur; earths and stone; plastering materials, lime and cement.	|21017035759	|453227988130	|432210952371|
|1	|Live Animals; Animal Products	|4	|Dairy produce; birds' eggs; natural honey; edible products of animal origin, not elsewhere specified or included.	|22365179914	|440678209617	|418313029703|
|5	|Mineral Products	|26	|Ores, slag and ash.	|15180156877	|431221959023	|416041802146|
|11	|Textiles And Textile Articles	|59	|Impregnated, coated, covered or laminated textile fabrics; textile articles of a kind suitable for industrial use.	|10350337411	|417705731832	|407355394421|
|15	|Base Metals And Articles Of Base Metal	|80	|Tin and articles thereof.	|448750745	|405857765798	|405409015053|
|10	|Pulp Of Wood Or Of Other Fibrous Cellulosic Material; Recovered (Waste And Scrap) Paper Or Paperboard; Paper And Paperboard And Articles Thereof	|47	|Pulp of wood or of other fibrous cellulosic material; recovered (waste and scrap) paper or paperboard.	|31427605920	|434154685985	|402727080065|
|15	|Base Metals And Articles Of Base Metal	|82	|Tools, implements, cutlery, spoons and forks, of base metal; parts thereof of base metal.	|9906392285	|396384626610	|386478234325|
|6	|Products Of The Chemical Or Allied Industries	|31	|Fertilisers.	|36336222437	|398912245341	|362576022904|
|6	|Products Of The Chemical Or Allied Industries	|35	|Albuminoidal substances; modified starches; glues; enzymes.	|8675308046	|350952757059	|342277449013|
|12	|Footwear, Headgear, Umbrellas, Sun Umbrellas, Walking-Sticks, Seat-Sticks, Whips, Riding-Crops And Parts Thereof; Prepared Feathers And Articles Made Therewith; Artificial Flowers; Articles Of Human Hair	|65	|Headgear and parts thereof.	|488312753	|321690847379	|321202534626|
|8	|Raw Hides And Skins, Leather, Furskins And Articles Thereof; Saddlery And Harness; Travel Goods, Handbags And Similar Containers; Articles Of Animal Gut (Other Than Silk-Worm Gut)	|41	|Raw hides and skins (other than furskins) and leather.	|8224146235	|318891082147	|310666935912|
|17	|Vehicles, Aircraft, Vessels And Associated Transport Equipment	|88	|Aircraft, spacecraft, and parts thereof.	|28806606294	|339446331409	|310639725115|
|2	|Vegetable Products	|11	|Products of the milling industry; malt; starches; inulin; wheat gluten.	|7975070835	|316298326373	|308323255538|
|12	|Footwear, Headgear, Umbrellas, Sun Umbrellas, Walking-Sticks, Seat-Sticks, Whips, Riding-Crops And Parts Thereof; Prepared Feathers And Articles Made Therewith; Artificial Flowers; Articles Of Human Hair	|67	|Prepared feathers and down and articles made of feathers or of down; artificial flowers; articles of human hair.	|851803219	|306164892495	|305313089276|
|17	|Vehicles, Aircraft, Vessels And Associated Transport Equipment	|89	|Ships, boats and floating structures.	|25603814857	|328138557790	|302534742933|
|11	|Textiles And Textile Articles	|58	|Special woven fabrics; tufted textile fabrics; lace; tapestries; trimmings; embroidery.	|5223142435	|271549400576	|266326258141|
|2	|Vegetable Products	|14	|Vegetable plaiting materials; vegetable products not elsewhere specified or included.	|30843544	|254769921573	|254739078029|
|10	|Pulp Of Wood Or Of Other Fibrous Cellulosic Material; Recovered (Waste And Scrap) Paper Or Paperboard; Paper And Paperboard And Articles Thereof	|49	|Printed books, newspapers, pictures and other products of the printing industry; manuscripts, typescripts and plans.	|2468326327	|256935421747	|254467095420|
|22	|Other Products	|99	|Other products	|15149342257	|261032839904	|245883497647|
|2	|Vegetable Products	|7	|Edible vegetables and certain roots and tubers.	|12761072294	|237381737931	|224620665637|
|11	|Textiles And Textile Articles	|57	|Carpets and other textile floor coverings.	|594774012	|221192223420	|220597449408|
|1	|Live Animals; Animal Products	|5	|Products of animal origin, not elsewhere specified or included.	|1670574474	|188378895776	|186708321302|
|18	|Optical, Photographic, Cinematographic, Measuring, Checking, Precision, Medical Or Surgical Instruments And Apparatus; Clocks And Watches; Musical Instruments; Parts And Accessories Thereof	|91	|Clocks and watches and parts thereof.	|2597311638	|180404413714	|177807102076|
|2	|Vegetable Products	|6	|Live trees and other plants; bulbs, roots and the like; cut flowers and ornamental foliage.	|111622432	|164607195964	|164495573532|
|15	|Base Metals And Articles Of Base Metal	|75	|Nickel and articles thereof.	|1262080677	|154791803247	|153529722570|
|17	|Vehicles, Aircraft, Vessels And Associated Transport Equipment	|86	|Railway or tramway locomotives, rolling-stock and parts thereof; railway or tramway track fixtures and fittings and parts thereof; mechanical (including electro-mechanical) traffic signalling equipment of all kinds.	|4191173021	|125945014963	|121753841942|
|15	|Base Metals And Articles Of Base Metal	|79	|Zinc and articles thereof.	|6946375093	|125026299943	|118079924850|
|11	|Textiles And Textile Articles	|53	|Other vegetable textile fibres; paper yarn and woven fabrics of paper yarn.	|1086771224	|72916796810	|71830025586|
|15	|Base Metals And Articles Of Base Metal	|78	|Lead and articles thereof.	|3121725277	|64456972135	|61335246858|
|15	|Base Metals And Articles Of Base Metal	|81	|Other base metals; cermets; articles thereof.	|1597368986	|56968387216	|55371018230|
|21	|Works Of Art, Collectors' Pieces And Antiques	|97	|Works of art, collectors' pieces and antiques.	|88850231	|53177932847	|53089082616|
|1	|Live Animals; Animal Products	|1	|Live animals.	|9021803961	|55682334748	|46660530787|
|1	|Live Animals; Animal Products	|2	|Meat and edible meat offal.	|10138706513	|41804222344	|31665515831|
|19	|Arms And Ammunition; Parts And Accessories Thereof	|93	|Arms and ammunition; parts and accessories thereof.	|4251750665	|19984169839	|15732419174|
|12	|Footwear, Headgear, Umbrellas, Sun Umbrellas, Walking-Sticks, Seat-Sticks, Whips, Riding-Crops And Parts Thereof; Prepared Feathers And Articles Made Therewith; Artificial Flowers; Articles Of Human Hair	|66	|Umbrellas, sun umbrellas, walking-sticks, seat-sticks, whips, riding-crops and parts thereof.	|352293056	|14531923003	|14179629947|
|6	|Products Of The Chemical Or Allied Industries	|37	|Photographic or cinematographic goods.	|1540525800	|11446109977	|9905584177|
|11	|Textiles And Textile Articles	|51	|Wool, fine or coarse animal hair; horsehair yarn and woven fabric.	|1669321607	|4521623461	|2852301854|
|8	|Raw Hides And Skins, Leather, Furskins And Articles Thereof; Saddlery And Harness; Travel Goods, Handbags And Similar Containers; Articles Of Animal Gut (Other Than Silk-Worm Gut)	|43	|Furskins and artificial fur; manufactures thereof.	|102362636	|2853910819	|2751548183|
|11	|Textiles And Textile Articles	|50	|Silk.	|80225084	|2149918977	|2069693893|
|9	|Wood And Articles Of Wood; Wood Charcoal; Cork And Articles Of Cork; Manufactures Of Straw, Of Esparto Or Of Other Plaiting Materials; Basketware And Wickerwork	|45	|Cork and articles of cork.	|94572149	|865590133	|771017984|
|6	|Products Of The Chemical Or Allied Industries	|36	|Explosives; pyrotechnic products; matches; pyrophoric alloys; certain combustible preparations.	|1887511945	|1975160361	|87648416|
|2	|Vegetable Products	|10	|Cereals.	|69503169724	|40022151088	|-29481018636|

### Insight
Indonesia’s trade structure over 2003–2024 shows strong cumulative surpluses in textiles, chemicals, processed foods, and selected manufacturing sectors.
However, product-level analysis reveals structural import dependence in cereals and certain energy-related commodities, highlighting sectoral asymmetries within broader trade categories.

## 7. Which product sectors (HS Sections) generate persistent trade surpluses or deficits?
### Query
``` SQL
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
```
### Result
|hs_section_code	|hs_section_name	|year_category	|
| ---------- | ---------- | ---------- |
|1	|Live Animals; Animal Products	|Persistent Surplus	|
|2	|Vegetable Products	|Mixed	|
|3	|Animal, Vegetable Or Microbial Fats And Oils And Their Cleavage Products; Prepared Edible Fats; Animal Or Vegetable Waxes	|Persistent Surplus	|
|4	|Prepared Foodstuffs; Beverages, Spirits And Vinegar; Tobacco And Manufactured Tobacco Substitutes; Products, Whether Or Not Containing Nicotine, Intended For Inhalation Without Combustion; Other Nicotine Containing Products Intended For The Intake Of Nicotine Into The Human Body	|Mixed	|
|5	|Mineral Products	|Persistent Surplus	|
|6	|Products Of The Chemical Or Allied Industries	|Mixed	|
|7	|Plastics And Articles Thereof; Rubber And Articles Thereof	|Persistent Surplus	|
|8	|Raw Hides And Skins, Leather, Furskins And Articles Thereof; Saddlery And Harness; Travel Goods, Handbags And Similar Containers; Articles Of Animal Gut (Other Than Silk-Worm Gut)	|Persistent Surplus	|
|9	|Wood And Articles Of Wood; Wood Charcoal; Cork And Articles Of Cork; Manufactures Of Straw, Of Esparto Or Of Other Plaiting Materials; Basketware And Wickerwork	|Persistent Surplus	|
|10	|Pulp Of Wood Or Of Other Fibrous Cellulosic Material; Recovered (Waste And Scrap) Paper Or Paperboard; Paper And Paperboard And Articles Thereof	|Persistent Surplus	|
|11	|Textiles And Textile Articles	|Persistent Surplus	|
|12	|Footwear, Headgear, Umbrellas, Sun Umbrellas, Walking-Sticks, Seat-Sticks, Whips, Riding-Crops And Parts Thereof; Prepared Feathers And Articles Made Therewith; Artificial Flowers; Articles Of Human Hair	|Persistent Surplus	|
|13	|Articles Of Stone, Plaster, Cement, Asbestos, Mica Or Similar Materials; Ceramic Products; Glass And Glassware	|Persistent Surplus	|
|14	|Natural Or Cultured Pearls, Precious Or Semi-Precious Stones, Precious Metals, Metals Clad With Precious Metal And Articles Thereof; Imitation Jewellery; Coin	|Persistent Surplus	|
|15	|Base Metals And Articles Of Base Metal	|Mixed	|
|16	|Machinery And Mechanical Appliances; Electrical Equipment; Parts Thereof; Sound Recorders And Reproducers, Television Image And Sound Recorders And Reproducers, And Parts And Accessories Of Such Articles	|Persistent Surplus	|
|17	|Vehicles, Aircraft, Vessels And Associated Transport Equipment	|Mixed	|
|18	|Optical, Photographic, Cinematographic, Measuring, Checking, Precision, Medical Or Surgical Instruments And Apparatus; Clocks And Watches; Musical Instruments; Parts And Accessories Thereof	|Persistent Surplus	|
|19	|Arms And Ammunition; Parts And Accessories Thereof	|Persistent Deficit	|
|20	|Miscellaneous Manufactured Articles	|Persistent Surplus	|
|21	|Works Of Art, Collectors' Pieces And Antiques	|Persistent Surplus	|
|22	|Other Products	|Persistent Surplus	|

### Insight
Indonesia’s sector-level trade balance over 2003–2024 indicates persistent structural surpluses in resource-based and labor-intensive industries, including mineral products, fats and oils, textiles, wood products, plastics, and paper. These sectors consistently generated export earnings across most years, reflecting Indonesia’s comparative advantages in natural resources and downstream processing.

At the same time, several industrial and capital-intensive sectors — such as chemicals, base metals, and vehicles — display mixed trade positions, suggesting cyclical sensitivity and ongoing import dependence for strategic inputs. Notably, arms and ammunition remain structurally deficit, indicating sustained reliance on foreign supply in defense-related products.

## 8. Are there trade partners that dominate specific product sectors (HS Sections)?
### Query
``` SQL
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
```
### Result
|partner_name	|hs_section_code	|hs_section_name	|country_section_value	|country_section_share	|
| ---------- | ---------- | ---------- | ---------- | ---------- |
|Japan	|19	|Arms And Ammunition; Parts And Accessories Thereof	|9350143679	|0.385796928053828	|
|Singapore	|21	|Works Of Art, Collectors' Pieces And Antiques	|14497754415	|0.272172516852961	|
|United States of America	|21	|Works Of Art, Collectors' Pieces And Antiques	|13399042903	|0.251545937801038	|

### Insight
Trade partner dominance at the HS Section level is limited. Only a small number of sectors show high concentration, such as Arms and Ammunition (Japan ~39%) and Works of Art (Singapore and the United States each above 25%). Most major trade sectors remain diversified across multiple partners, suggesting relatively low partner-level dependency at the aggregated sector level.
