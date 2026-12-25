-- ブロックの合計支出額は、契約の金額の合計と一致する。2024 年度のシートには一致しないブロックが数件ある
select review_year, count(*) as mismatched
from (
    select review_year, project_id, block_number, block_name, any_value(block_amount) as block_amount, sum(amount) as amount
    from {{ ref('expenditures') }}
    group by all
)
where block_amount <> amount
group by review_year
having mismatched > 20
