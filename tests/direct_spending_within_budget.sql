{{ config(severity = 'warn') }}
-- 府省庁からの直接の支出が、その年度の予算の 3 倍を超える事業。シートの入力の誤りの可能性がある。値は直さず知らせる
with direct_blocks as (
    select review_year, project_id, payee_block_number as block_number
    from {{ ref('block_flows') }}
    group by all
    having bool_or(from_ministry) and count(payer_block_number) = 0
),

direct as (
    select review_year, project_id, sum(e.amount) as amount
    from {{ ref('expenditures') }} as e
    semi join direct_blocks using (review_year, project_id, block_number)
    group by all
),

indirect as (
    select review_year, project_id, sum(amount) as amount
    from {{ ref('indirect_costs') }}
    group by all
),

compared as (
    select b.review_year, b.project_id, b.current_appropriation, b.execution_amount,
        d.amount as direct_amount, d.amount + coalesce(i.amount, 0) as spent_amount
    from {{ ref('budgets') }} as b
    join direct as d using (review_year, project_id)
    left join indirect as i using (review_year, project_id)
    where b.budget_year = b.review_year - 1
)

select review_year, project_id, current_appropriation, execution_amount, direct_amount
from compared
where current_appropriation > 0 and direct_amount > 3 * greatest(current_appropriation, coalesce(execution_amount, 0))
