{# 地域×月。月次は購入だけの指数で、全国と地方だけにある #}

select
    area_level,
    area_code,
    area_name,
    year,
    period as month,
    make_date(year, period, 1) as period_start_date,
    price_index,
    price_index_seasonally_adjusted,
    'https://www.fhfa.gov/hpi/download/monthly/hpi_master.csv' as source_url
from {{ ref('stg_master') }}
where frequency = 'monthly'
order by area_level, area_code, period_start_date
