-- 地域の種類とコードがどの行にもある
select 'annual' as period_type, area_level, area_code from {{ ref('house_prices_indexes_by_area_annual') }}
where area_level is null or area_code is null
union all
select 'quarterly', area_level, area_code from {{ ref('house_prices_indexes_by_area_quarterly') }}
where area_level is null or area_code is null
union all
select 'monthly', area_level, area_code from {{ ref('house_prices_indexes_by_area_monthly') }}
where area_level is null or area_code is null
