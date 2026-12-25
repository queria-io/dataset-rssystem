{# 5-2 支出先_支出ブロックのつながり。金額は円。
   1 つの CSV に、資金の流れの行と、国自らが支出する間接経費の行がある。どちらも無い行は、記載の無い事業 #}

select
    cast(事業年度 as integer) as review_year,
    予算事業ID as project_id,
    cast(行番号 as integer) as line_number,
    支出元の支出先ブロック as payer_block_number,
    支出先の支出先ブロック as payee_block_number,
    cast(担当組織からの支出 as boolean) as from_ministry,
    資金の流れの補足情報 as notes,
    国自らが支出する間接経費の項目 as expense_item,
    cast(trim(国自らが支出する間接経費の金額) as bigint) as amount,
    支出先の支出先ブロック is not null as is_flow,
    国自らが支出する間接経費 is not null as is_indirect_cost,
    国自らが支出する間接経費 as expense_name,
    filename as source_path
from {{ ref('raw_block_flows') }}
