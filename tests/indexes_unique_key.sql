-- 1 地域の 1 時期が 1 行になっている
select 'annual' as period_type, area_level, area_code, year::varchar as key
from {{ ref('house_prices_indexes_by_area_annual') }} group by all having count(*) > 1
union all
select 'quarterly', area_level, area_code, index_type || period_start_date
from {{ ref('house_prices_indexes_by_area_quarterly') }} group by all having count(*) > 1
union all
select 'monthly', area_level, area_code, period_start_date::varchar
from {{ ref('house_prices_indexes_by_area_monthly') }} group by all having count(*) > 1
