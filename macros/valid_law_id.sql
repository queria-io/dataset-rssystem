{# 15 文字の法令 ID だけを返す。改正ごとの法令履歴 ID（法令 ID、施行日、改正した法令の ID を _ でつないだもの）は
   先頭の法令 ID にする。それ以外は NULL #}
{% macro valid_law_id(column) %}
nullif(regexp_extract({{ column }}, '^([1-5][0-9]{2}[0-9A-Z]{12})(_.*)?$', 1), '')
{% endmacro %}
