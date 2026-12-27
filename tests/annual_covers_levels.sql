-- 7 種類の地域がそろい、それぞれの指数がある
select levels.area_level
from (values ('nation'), ('state'), ('metropolitan_area'), ('nonmetropolitan_area'), ('county'), ('zip_code_area'), ('tract'))
    as levels (area_level)
left join {{ ref('house_prices_indexes_by_area_annual') }} using (area_level)
group by all
having count(price_index) = 0
