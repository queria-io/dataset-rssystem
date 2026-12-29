# 行政事業レビュー見える化サイト

内閣官房行政改革推進本部事務局が[行政事業レビュー見える化サイト（RS システム）](https://rssystem.go.jp)で公開する、国の予算事業のレビューシートを SQL で検索できるテーブルにしたデータセットです。全府省庁の予算事業を収録しています。

## 収録内容

内閣官房行政改革推進本部事務局が行政事業レビュー見える化サイト（RS システム）で公開する、国の予算事業のレビューシートのデータです。全府省庁の予算事業を収録しています。

行政事業レビュー（review）は、予算事業の一覧（review.projects）、根拠法令（review.legal_bases）、政策・施策（review.policies）、関係する計画・通知等（review.related_plans）、予算年度ごとの予算と執行（review.budgets）、支出先と契約（review.expenditures）、支出先ブロックのあいだの資金の流れ（review.block_flows）、府省庁が自ら使った間接経費（review.indirect_costs）です。事業年度と予算事業 ID で結合できます。根拠法令の法令 ID は e-Gov 法令検索の法令 ID で、e_gov データセットの法令と結合できます。支出先には国税庁の法人番号があります。毎月、最新の CSV を取得します。

## 行政事業レビュー（review）

| テーブル | 内容 |
| --- | --- |
| `review.projects` | 1 行が 1 事業年度の 1 予算事業。所管の府省庁・局・課、事業の目的・概要、開始と終了の年度、実施方法 |
| `review.legal_bases` | 1 行が 1 事業の 1 根拠法令。法令名・法令番号・e-Gov の法令 ID・条・項・号 |
| `review.policies` | 1 行が 1 事業の 1 施策。政策評価の政策・施策 |
| `review.related_plans` | 1 行が 1 事業の 1 文書。関係する計画・通知等の名前と URL |
| `review.budgets` | 1 行が 1 事業の 1 予算年度。当初予算・補正予算・歳出予算現額・執行額などの合計（円） |
| `review.expenditures` | 1 行が 1 事業の 1 支出先の 1 契約。支出先ブロック、支出先名・法人番号・所在地、契約概要・金額（円）・契約方式・入札者数・落札率 |
| `review.block_flows` | 1 行が 1 事業の 1 つの資金の流れ。どの支出先ブロックからどの支出先ブロックへ支払われたか、府省庁からの直接の支出か |
| `review.indirect_costs` | 1 行が 1 事業の 1 項目。府省庁が自ら使った事務費・旅費などの金額（円） |

- `review_year`（事業年度）はレビューシートの年度です。今は 2024 年度から 2026 年度のシートがあります
- `project_id`（予算事業 ID）は RS システムが予算事業ごとに付ける ID です。多くの事業は年度をまたいで同じ ID です
- `review.projects.source_url` は RS システムでその事業のレビューシートを検索した画面の URL です。検索結果の「詳細」からレビューシートを開けます
- `review.legal_bases.law_id` は e-Gov 法令検索の法令 ID です。`e_gov.laws.laws` と結合できます。法令 ID の形でない値は NULL にし、シートの値は `reported_law_id` に残しています
- `review.expenditures.legal_entity_number` は国税庁の法人番号です。検査用数字の合わない値と、法人番号の無い支出先を表す `9999999999999` は NULL にし、シートの値は `reported_legal_entity_number` に残しています。ブロックと支出先の合計支出額は契約の行ごとに繰り返し入るので、支出先が受け取った額は `amount` の合計です
- 先へ支払われたお金（再委託など）は、別のブロックの行にもあります。事業や国全体の支出額は、`review.block_flows` で府省庁から直接支出したブロックに絞って合計します

## 使い方

国土交通省の予算事業と根拠法令:

```sql
SELECT p.project_name, l.law_title, l.article, b.initial_budget
FROM rssystem.review.projects AS p
JOIN rssystem.review.legal_bases AS l USING (review_year, project_id)
LEFT JOIN rssystem.review.budgets AS b
  ON b.review_year = p.review_year AND b.project_id = p.project_id AND b.budget_year = p.review_year
WHERE p.review_year = 2025 AND p.ministry = '国土交通省'
ORDER BY b.initial_budget DESC NULLS LAST;
```

ある法律を根拠にする事業を府省庁をまたいで検索する:

```sql
SELECT p.ministry, p.project_name, l.article
FROM rssystem.review.legal_bases AS l
JOIN rssystem.review.projects AS p USING (review_year, project_id)
WHERE l.review_year = 2025 AND l.law_id = '332AC0000000177';  -- 水道法
```

一般競争契約で入札者が 1 者だった契約の多い支出先:

```sql
SELECT p.ministry, e.supplier_name, e.legal_entity_number, count(*) AS contracts, sum(e.amount) AS amount
FROM rssystem.review.expenditures AS e
JOIN rssystem.review.projects AS p USING (review_year, project_id)
WHERE e.review_year = 2025 AND e.contract_method LIKE '一般競争契約%' AND e.bidder_count = 1
GROUP BY ALL
ORDER BY amount DESC;
```

府省庁から直接受け取った額の多い支出先:

```sql
WITH direct_blocks AS (
  SELECT review_year, project_id, payee_block_number AS block_number
  FROM rssystem.review.block_flows
  GROUP BY ALL
  HAVING bool_or(from_ministry) AND count(payer_block_number) = 0
)
SELECT e.legal_entity_number, any_value(e.supplier_name) AS supplier_name, sum(e.amount) AS amount
FROM rssystem.review.expenditures AS e
SEMI JOIN direct_blocks USING (review_year, project_id, block_number)
WHERE e.review_year = 2026 AND e.legal_entity_number IS NOT NULL
GROUP BY e.legal_entity_number
ORDER BY amount DESC;
```

## 数字の検査

ビルドのたびに、表をまたいで次のことを確かめます。

- 府省庁からの直接の支出と間接経費の合計が、9 割以上の事業で前年度の執行額と 1% 以内で一致する
- 流れの支払い元と支払い先のブロックが、支出先の CSV にある
- 支出先の法人番号が、国税庁の法人番号の一覧（`houjin_bangou`）にある。無い番号が 40 種類を超えると公開しない
- 直接の支出が予算の 3 倍を超える事業と、受け取った額より多く先へ支払ったブロックを知らせる。シートの入力の誤りの可能性がありますが、値は直しません

## 出典と利用条件

[CSV データのダウンロード](https://rssystem.go.jp/download-csv)のレビューシートの CSV（1-2 事業概要等、1-3 政策・施策、法令等、2-1 予算・執行_サマリ、5-1 支出先_支出情報、5-2 支出先_支出ブロックのつながり）を取得して加工しています。

- 行政事業レビュー見える化サイトのコンテンツは[公共データ利用規約（第1.0版）](https://www.digital.go.jp/resources/open_data/public_data_license_v1.0)に準拠した条件で提供されています（[利用規約](https://rssystem.go.jp/terms)）
- 使うときは「出典：行政事業レビュー見える化サイト（https://rssystem.go.jp）を加工して作成」のように、出典と加工したことを明記してください
- 根拠法令名などは RS システムが e-Gov 法令検索から、法人番号は国税庁法人番号公表サイトから取得した値です。利用規約のとおり、その提供元の利用条件にも従ってください

## 収録範囲の注意

- 基金シートとセグメントシートは含みません
- 予算・執行は予算年度ごとの合計です。会計・勘定ごとの内訳は含みません
- 効果発現経路・点検評価、支出先の費目・使途と国庫債務負担行為等の CSV はまだ取り込んでいません

## 修正履歴

2026-12-27 に、`review.expenditures` の 2024 年度・予算事業 ID 3921（支出情報 CSV の本文 58,277 行目）で、ブロックの合計支出額を 1,505,264,000 円から 22,820,000 円に、役割を「情報検索システムの提供」から「文献複写サービスの提供」に修正しました。

番号と名称が同じブロックが続いたため、直前のブロックの値を引き継いでいました。合計支出額が入った行を新しいブロックの先頭として扱い、2024〜2026 年度の全 297,253 行を修正前後で比較して、変更がこの 1 行の 2 列だけであることを確認しました。

## ライセンス

このリポジトリのコードのライセンスは [MIT](LICENSE.md) です。データには適用されません。データの利用条件は、出典の説明を確認してください。
