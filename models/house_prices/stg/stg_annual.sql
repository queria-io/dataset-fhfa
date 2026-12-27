{# 地域の種類ごとのファイルを 1 つの形にそろえる #}

{% set levels = {
    'national': {'level': "'nation'", 'code': "'US'", 'name': "'United States'"},
    'state': {'level': "'state'", 'code': '"FIPS"', 'name': '"State"'},
    'metropolitan_area': {
        'level': "case when length(\"CBSA\") = 2 then 'nonmetropolitan_area' else 'metropolitan_area' end",
        'code': '"CBSA"', 'name': '"Name"',
    },
    'county': {'level': "'county'", 'code': '"FIPS code"', 'name': '"County"'},
    'zip_code_area': {'level': "'zip_code_area'", 'code': '"Five-Digit ZIP Code"', 'name': '"Five-Digit ZIP Code"'},
} %}

{% for file, columns in levels.items() %}
select
    {{ columns.level }} as area_level,
    {{ columns.code }} as area_code,
    {{ columns.name }} as area_name,
    "Year"::integer as year,
    -- Excel の値は 2 桁の小数が 32.619999… のように入っている
    round("HPI"::double, 2) as price_index,
    round("HPI with 1990 base"::double, 2) as price_index_1990_base,
    round("HPI with 2000 base"::double, 2) as price_index_2000_base,
    round("Annual Change (%)"::double, 2) as annual_change_percent
from {{ ref('raw_annual_' ~ file) }}
union all
{% endfor %}
select
    'tract' as area_level,
    tract as area_code,
    tract as area_name,
    year::integer as year,
    hpi::double as price_index,
    hpi1990::double as price_index_1990_base,
    hpi2000::double as price_index_2000_base,
    annual_change::double as annual_change_percent
from {{ ref('raw_annual_tract') }}
