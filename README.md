# 米国の住宅価格指数（FHFA HPI）

米国連邦住宅金融庁（Federal Housing Finance Agency）が公表する住宅価格指数（House Price Index）です。戸建て住宅の価格が、どれだけ上がったか、下がったかを地域ごとに表します。

| テーブル | 内容 |
| --- | --- |
| `house_prices.indexes_by_area_annual` | 全国・州・都市圏・郡・郵便番号・tract ごとの年次の指数（1975 年から） |
| `house_prices.indexes_by_area_quarterly` | 全国・地方・州・都市圏ごとの四半期の指数。購入だけ・全取引・拡張データの 3 種類 |
| `house_prices.indexes_by_area_monthly` | 全国・地方ごとの月次の指数（1991 年から） |

## 読み方

- 価格の高さではなく、変化を表す指数です。地域どうしで比べるのは、同じ期間の伸びだけにしてください
- 物価の変動は除いていません
- `area_level` で地域の種類を 1 つに絞ってください。四半期の表は `index_type` も 1 つに絞ってください
- 小さな地域の年次の指数を、配布元は開発中（developmental）のものと説明しています

## 使い方

2019 年から 2024 年までの伸びが大きい州を出す:

```sql
SELECT area_name,
    100 * (max(price_index) FILTER (WHERE year = 2024) / max(price_index) FILTER (WHERE year = 2019) - 1) AS growth_percent
FROM fhfa.house_prices.indexes_by_area_annual
WHERE area_level = 'state'
GROUP BY area_name
ORDER BY growth_percent DESC
LIMIT 10;
```

## 出典と利用条件

- 出典: FHFA HPI®、[House Price Index Datasets](https://www.fhfa.gov/data/hpi/datasets)
- 配布元は、データを自由に使えると説明し、`Source: FHFA HPI®` のような出典の表示を勧めています（[FAQ](https://www.fhfa.gov/faqs/hpi) の 32）
- 指数は公表された数値のままです。地域の種類とコードの列を加え、`us_census` と同じ値にそろえています
- 移動式住宅（manufactured homes）・差し押さえを除いた指数・プエルトリコ・3 桁の郵便番号の指数は収録していません
- このデータセットは FHFA が作成・承認したものではありません

## ライセンス

このリポジトリのコードのライセンスは [MIT](LICENSE.md) です。データには適用されません。データの利用条件は、出典の説明を確認してください。
