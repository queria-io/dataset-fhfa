{# 指数の種類×地域×四半期 #}

select
    index_type,
    area_level,
    area_code,
    area_name,
    year,
    period as quarter,
    make_date(year, period * 3 - 2, 1) as period_start_date,
    price_index,
    price_index_seasonally_adjusted,
    relative_standard_error,
    note,
    'https://www.fhfa.gov/hpi/download/monthly/hpi_master.csv' as source_url
from {{ ref('stg_master') }}
where frequency = 'quarterly'
order by index_type, area_level, area_code, period_start_date
