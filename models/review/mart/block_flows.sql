{# 5-2 のうち資金の流れ。1 行が、支出先ブロックへの 1 つの流れ #}

select
    s.review_year, s.project_id, s.line_number, s.payer_block_number, s.payee_block_number,
    s.from_ministry, s.notes, f.sha256 as source_sha256
from {{ ref('stg_block_flows') }} as s
left join {{ ref('stg_source_file') }} as f on list_contains(f.paths, s.source_path)
where s.is_flow
