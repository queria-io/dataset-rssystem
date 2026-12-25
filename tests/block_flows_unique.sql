-- CSV の行ごとに 1 行
select review_year, line_number
from {{ ref('block_flows') }}
group by all
having count(*) > 1
