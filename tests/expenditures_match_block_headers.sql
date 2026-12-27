-- ブロックの先頭にある契約には、番号と名称が直前と同じでも、その行のブロック情報を使う
select s.review_year, s.project_id, s.line_number
from {{ ref('stg_expenditures') }} as s
left join {{ ref('expenditures') }} as e using (review_year, line_number)
where s.is_contract
  and s.block_amount is not null
  and (
      e.line_number is null
      or e.block_amount is distinct from s.block_amount
      or e.block_role is distinct from s.block_role
      or e.block_supplier_count is distinct from s.block_supplier_count
  )
