---
$schema: https://fdl.queria.io/schemas/table/v1.json
table: house_prices.indexes_by_area_annual
title:
  ja: 米国の地域ごとの住宅価格指数（年次）
  en: Annual house price indexes by area of the United States
description:
  ja: |-
    米国の戸建て住宅の価格の動きを、全国から tract まで 7 種類の地域ごとに表した年次の指数です。1 行が 1 地域の 1 年です。

    - area_level を 1 つに絞ってから使ってください
    - 価格の高さは分かりません。地域どうしで比べるのは、同じ期間の伸びだけにしてください
    - 物価の変動は除いていません
  en: |-
    Annual indexes of single-family house prices for seven kinds of areas of the United States, from the nation to census tracts. One row is one year for one area.

    - Filter area_level to one value before use
    - The index does not show price levels. Between areas, compare only growth over the same period
    - The index is nominal and is not adjusted for inflation
primary_key:
- area_level
- area_code
- year
sources:
- hpi
columns:
- name: area_level
  title:
    ja: 地域の種類
    en: Kind of area
  description:
    ja: 全国・州・都市圏・州の都市圏以外・郡・郵便番号・tract（約 4,000 人の区画）の 7 種類。例は county（郡）
    en: One of nation, state, metropolitan_area, nonmetropolitan_area (the part of a state outside metropolitan areas), county, zip_code_area (five-digit ZIP codes) and tract (about 4,000 people)
  dimension: categorical
- name: area_code
  title:
    ja: 地域コード
    en: Area code
  description:
    ja: 州は 2 桁、郡は 5 桁、tract は 11 桁の FIPS コード。都市圏と郵便番号は 5 桁。都市圏以外は州の 2 桁。全国は US
    en: FIPS codes of 2 digits for states, 5 for counties and 11 for tracts. 5 digits for metropolitan areas and ZIP codes. The 2-digit state code for areas outside metropolitan areas. US for the nation
- name: area_name
  title:
    ja: 地域名
    en: Area name
  description:
    ja: 英語。郡は County を付けない名前。tract と郵便番号はコードと同じ
    en: County names leave out the word County. Same as the code for tracts and ZIP codes
- name: state_code
  title:
    ja: 州コード
    en: State code
  description:
    ja: 2 桁の FIPS コード。全国・都市圏・郵便番号は NULL
    en: 2-digit FIPS code. NULL for the nation, metropolitan areas and ZIP codes
- name: county_code
  title:
    ja: 郡コード
    en: County code
  description:
    ja: 5 桁の FIPS コード。郡と tract だけにある
    en: 5-digit FIPS code. Only for counties and tracts
- name: year
  title:
    ja: 年
    en: Year
- name: price_index
  title:
    ja: 価格指数
    en: Price index
  description:
    ja: その地域の最初の年を 100 とした指数。最初の年は地域によって違う。値が公表されていない年は NULL
    en: The first year for each area is 100, and the first year differs by area. NULL for years without a published value
- name: price_index_1990_base
  title:
    ja: 1990 年を 100 とした価格指数
    en: Price index, 1990 = 100
  description:
    ja: 1990 年の値が無い地域は NULL
    en: NULL for areas without a value for 1990
- name: price_index_2000_base
  title:
    ja: 2000 年を 100 とした価格指数
    en: Price index, 2000 = 100
  description:
    ja: 2000 年の値が無い地域は NULL
    en: NULL for areas without a value for 2000
- name: annual_change_percent
  title:
    ja: 前年からの変化率
    en: Annual change (%)
  description:
    ja: 単位は %
    en: Percent change from the previous year
- name: source_url
  title:
    ja: 出典 URL
    en: Source URL
  description:
    ja: この行の値が入っている配布元のファイル
    en: File at the source that holds the value
---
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
