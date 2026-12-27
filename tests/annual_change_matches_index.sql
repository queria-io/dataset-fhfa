-- 前年からの変化率が、指数の比と丸めの範囲で合う。列の取り違えがあると外れる
with changes as (
    select
        *,
        100 * (price_index / lag(price_index) over areas - 1) as computed,
        year - lag(year) over areas as gap,
        -- 指数は小数第 2 位までなので、指数が小さいほど変化率の誤差が大きい
        0.01 + 2 / lag(price_index) over areas as tolerance
    from {{ ref('house_prices_indexes_by_area_annual') }}
    window areas as (partition by area_level, area_code order by year)
)

select * from changes
where gap = 1 and abs(computed - annual_change_percent) > tolerance
