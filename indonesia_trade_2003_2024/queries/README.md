``` SQL
SELECT COALESCE(unsd_methodology.country_name, helper.country_unsd, trade.partner_name) AS Country_Name
FROM indonesia_trade_2003_2024.trade
	LEFT JOIN indonesia_trade_2003_2024.helper ON indonesia_trade_2003_2024.trade.partner_name = indonesia_trade_2003_2024.helper.country_asean
	LEFT JOIN indonesia_trade_2003_2024.unsd_methodology ON COALESCE(indonesia_trade_2003_2024.helper.country_unsd, indonesia_trade_2003_2024.trade.partner_name) = indonesia_trade_2003_2024.unsd_methodology.country_name
GROUP BY COALESCE(unsd_methodology.country_name, helper.country_unsd, trade.partner_name)
ORDER BY COALESCE(unsd_methodology.country_name, helper.country_unsd, trade.partner_name) ASC
```
### Result
| Country_Name |
| ---------- |
| Afghanistan |
| Åland Islands |
| Albania |
| Algeria |
| American Samoa |
| Andorra |
| Angola |
