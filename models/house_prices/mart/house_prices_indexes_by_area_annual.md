# 使うときの注意

`area_level` の値は次の 7 つです。

- `nation`: 全国
- `state`: 州
- `metropolitan_area`: 都市圏
- `nonmetropolitan_area`: 州の中で、都市圏に入らない地域
- `county`: 郡
- `zip_code_area`: 郵便番号
- `tract`: 約 4,000 人の区画

## 指数の作り方

- 同じ住宅が 2 回以上取引や借り換えの対象になった記録から、価格の変化を測った指数です。対象は、Fannie Mae と Freddie Mac が買い取った住宅ローンの付いた戸建て住宅です。現金だけの購入などは含みません
- 小さな地域の年次の指数を、FHFA は開発中（developmental）のものと説明しています
- 郵便番号は `us_census` の `zip_code_area`（ZCTA）とほぼ同じコードですが、範囲が完全には一致しません
- 指数の無い郡・郵便番号・tract もあります

## ほかの統計と結合する

`us_census` の各表と `area_level`・`area_code` で結合できます。郡ごとに、2019 年から 2024 年までの伸びと、持ち家の価格の中央値を並べる例です。

```sql
SELECT i.area_name,
    100 * (max(h.price_index) FILTER (WHERE h.year = 2024) / max(h.price_index) FILTER (WHERE h.year = 2019) - 1) AS growth_percent,
    any_value(i."B25077_001E") AS median_home_value
FROM fhfa.house_prices.indexes_by_area_annual h
JOIN us_census.acs.b25077 i USING (area_level, area_code)
WHERE h.area_level = 'county'
GROUP BY i.area_name
ORDER BY growth_percent DESC NULLS LAST
LIMIT 10;
```
