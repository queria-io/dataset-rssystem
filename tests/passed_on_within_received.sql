{{ config(severity = 'warn') }}
-- 支出先ブロックが先へ支払った額は、受け取った額を超えない。自己資金などを足して支払うと超えることがあるので、値は直さず知らせる。
-- 支払い元が 1 つのブロックだけのものを比べる
with blocks as (
    select review_year, project_id, block_number, sum(amount) as amount
    from {{ ref('expenditures') }}
    group by all
),

payers as (
    select review_year, project_id, payee_block_number as block_number, any_value(payer_block_number) as payer_block_number
    from {{ ref('block_flows') }}
    group by all
    having count(distinct payer_block_number) = 1 and not bool_or(from_ministry)
),

passed_on as (
    select review_year, project_id, payer_block_number as block_number, sum(b.amount) as passed_amount
    from payers
    join blocks as b using (review_year, project_id, block_number)
    group by all
)

select review_year, project_id, block_number, amount, passed_amount
from passed_on
join blocks using (review_year, project_id, block_number)
where passed_amount > 1.01 * amount
