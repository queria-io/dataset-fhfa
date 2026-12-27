{# 地域×年。全国から tract まで #}

{% set files = {
    'nation': 'hpi_at_national.xlsx',
    'state': 'hpi_at_state.xlsx',
    'metropolitan_area': 'hpi_at_cbsa.xlsx',
    'nonmetropolitan_area': 'hpi_at_cbsa.xlsx',
    'county': 'hpi_at_county.xlsx',
    'zip_code_area': 'hpi_at_zip5.xlsx',
    'tract': 'hpi_at_tract.csv',
} %}

select
    area_level,
    area_code,
    area_name,
    -- 都市圏と郵便番号は州をまたぐことがあり、コードに州が入っていない
    case when area_level in ('state', 'nonmetropolitan_area', 'county', 'tract') then left(area_code, 2) end as state_code,
    case when area_level in ('county', 'tract') then left(area_code, 5) end as county_code,
    year,
    price_index,
    price_index_1990_base,
    price_index_2000_base,
    annual_change_percent,
    'https://www.fhfa.gov/hpi/download/annual/' || case area_level
        {% for level, file in files.items() %}
        when '{{ level }}' then '{{ file }}'
        {% endfor %}
    end as source_url
from {{ ref('stg_annual') }}
order by area_level, area_code, year
