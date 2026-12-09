{# 2-1 予算・執行_サマリ。金額は円。会計区分は内訳の行でも空のことがあるので使わない。
   予算年度ごとの合計の行は無く、会計・勘定ごとの内訳の行それぞれに同じ合計の値が入る。予算年度の無い行は予算の記載が無い事業。
   執行率は百分率なので、比率にする #}

select
    cast(事業年度 as integer) as review_year,
    予算事業ID as project_id,
    cast(予算年度 as integer) as budget_year,
    cast("当初予算（一般会計・特別会計合計）" as bigint) as initial_budget,
    cast("補正予算（一般会計・特別会計合計）" as bigint) as supplementary_budget,
    cast("前年度から繰越し（一般会計・特別会計合計）" as bigint) as carried_over_from_previous,
    cast("予備費等（一般会計・特別会計合計）" as bigint) as reserve_funds,
    cast("計（一般会計・特別会計歳出予算現額合計）" as bigint) as current_appropriation,
    cast("執行額（一般会計・特別会計合計）" as bigint) as execution_amount,
    cast(執行率 as double) / 100 as execution_rate,
    cast("翌年度要求額（一般会計・特別会計合計）" as bigint) as next_year_request,
    主な増減理由 as change_reason,
    その他特記事項 as remarks,
    filename as source_path
from {{ ref('raw_budget_summaries') }}
