{# 月次と四半期の指数をまとめた CSV。取得したままの形 #}

select * from read_csv('data/master.csv', header = true, all_varchar = true)
