{# 主要な系列（traditional）だけにし、地域コードを年次の表とそろえる #}

with states as (
    select distinct "Abbreviation" as abbreviation, "FIPS" as state_code
    from {{ ref('raw_annual_state') }}
)

select
    replace(hpi_flavor, '-', '_') as index_type,
    frequency,
    case
        when place_id = 'USA' then 'nation'
        when level = 'USA or Census Division' then 'census_division'
        when level = 'State' then 'state'
        when level = 'MSA' then 'metropolitan_area'
    end as area_level,
    case
        when place_id = 'USA' then 'US'
        when level = 'State' then state_code
        else place_id
    end as area_code,
    place_name as area_name,
    yr::integer as year,
    period::integer as period,
    index_nsa::double as price_index,
    index_sa::double as price_index_seasonally_adjusted,
    rstderr::double as relative_standard_error,
    nullif(trim(note, e' \t'), '') as note
from {{ ref('raw_master') }}
left join states on level = 'State' and place_id = abbreviation
where hpi_type = 'traditional'
