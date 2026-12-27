-- 根拠法令の法令 ID は 15 文字の形。シートの値が法令 ID でない行が増えたら、書き方が変わっていないか見る
{{ config(severity='error', warn_if='> 40', error_if='> 200') }}
select review_year, project_id, reported_law_id
from {{ ref('legal_bases') }}
where reported_law_id is not null and law_id is null
