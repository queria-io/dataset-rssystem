{# 1 事業 1 行にまとめ、主要経費をリストにする #}

with projects as (
    select
        review_year,
        project_id,
        project_name,
        source_url,
        policy_ministry,
        ministry,
        bureau,
        department,
        division,
        office,
        purpose,
        issues,
        overview,
        overview_url,
        project_category,
        start_year,
        is_start_year_unknown,
        end_year,
        has_no_end_year,
        list(distinct major_expense_item order by major_expense_item)
            filter (where major_expense_item is not null) as major_expense_items,
        has_direct_method,
        has_subsidy_method,
        has_burden_method,
        has_grant_method,
        has_contribution_method,
        has_other_method,
        former_project_number,
        notes,
        source_path
    from {{ ref('stg_project_overviews') }}
    group by all
)

select p.* exclude (source_path), f.sha256 as source_sha256
from projects as p
left join {{ ref('stg_source_file') }} as f on list_contains(f.paths, p.source_path)
