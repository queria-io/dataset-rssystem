{# 13 桁で、検査用数字（1 桁目）が残りの 12 桁と合う値だけを法人番号として返す。それ以外は NULL。
   検査用数字 = 9 - ((右から数えて偶数番目の数字の和 × 2 + 奇数番目の数字の和) を 9 で割った余り)。
   9999999999999 は、レビューシートで法人番号の無い支出先に使われる値。検査用数字が合うので、名指しで外す #}
{% macro valid_legal_entity_number(column) %}
case
    when regexp_matches({{ column }}, '^[1-9][0-9]{12}$')
        and {{ column }} <> '9999999999999'
        and 9 - list_sum([
            try_cast(substr({{ column }}, 14 - i, 1) as integer) * (case when i % 2 = 0 then 2 else 1 end)
            for i in range(1, 13)
        ]) % 9 = try_cast(substr({{ column }}, 1, 1) as integer)
    then {{ column }}
end
{% endmacro %}
