-- 流れの支払い元と支払い先のブロックは、支出先の CSV にある。expenditures は契約の行の無いブロックを含まないので、stg と比べる
with ends as (
    select review_year, project_id, payee_block_number as block_number from {{ ref('block_flows') }}
    union
    select review_year, project_id, payer_block_number from {{ ref('block_flows') }} where payer_block_number is not null
)

select *
from ends
anti join {{ ref('stg_expenditures') }} using (review_year, project_id, block_number)
