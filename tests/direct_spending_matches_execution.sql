-- 府省庁からの直接の支出と間接経費の合計は、9 割以上の事業で前年度の執行額と 1% 以内で一致する。
-- 直接と経由の取り違えや、金額の単位・列の変化に気づくため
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

select review_year, avg(cast(abs(spent_amount - execution_amount) <= 0.01 * execution_amount as integer)) as matched
from compared
where execution_amount > 0
group by review_year
having matched < 0.9
