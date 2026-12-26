-- 支出先の法人番号は、法人番号の台帳 (houjin_bangou) にある
-- 台帳は検索対象除外の法人を含まないので、少数は警告にとどめる
{{ config(severity='error', warn_if='!= 0', error_if='> 40') }}
select e.legal_entity_number, min(e.supplier_name) as supplier_name
from {{ ref('expenditures') }} as e
left join houjin_bangou.legal_entities.legal_entity_numbers as r
    on e.legal_entity_number = r.legal_entity_number
where e.legal_entity_number is not null
  and r.legal_entity_number is null
group by all
