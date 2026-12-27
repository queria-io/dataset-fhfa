{# 年次の指数（tract）の CSV。取得したままの形 #}

select * from read_csv('data/tract.csv', header = true, all_varchar = true)
