{# 年次の指数（national）の Excel。6 行目が見出し。取得したままの形 #}

select * from read_xlsx('data/national.xlsx', range = 'A6:H2000000', header = true, all_varchar = true, stop_at_empty = true)
