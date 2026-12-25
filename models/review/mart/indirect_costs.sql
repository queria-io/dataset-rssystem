{# 5-2 のうち国自らが支出する間接経費 #}

select
    s.review_year, s.project_id, s.line_number, s.expense_name, s.expense_item, s.amount,
    f.sha256 as source_sha256
from {{ ref('stg_block_flows') }} as s
left join {{ ref('stg_source_file') }} as f on list_contains(f.paths, s.source_path)
where s.is_indirect_cost
