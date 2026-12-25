{# 5-2 支出先_支出ブロックのつながり。取得したままの形。年度ごとの CSV を列名で縦に並べる #}

select * from read_csv('data/*/5-2.csv', all_varchar = true, filename = true, union_by_name = true)
