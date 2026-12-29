---
$schema: https://fdl.queria.io/schemas/table/v1.json
table: review.block_flows
title:
  ja: 支出先ブロックのつながり
  en: Flows between payee blocks
description:
  ja: |-
    予算事業のお金が、どの支出先ブロックからどの支出先ブロックへ流れたかの一覧です。1 行が 1 つの流れです。シートの「資金の流れ」の図の線に当たります。

    - 支出の流れは、review_year の前の年度に支払ったものです。2025 年度の支出は review_year = 2026 の行にあります
    - from_ministry が true の行は、事業を担当する府省庁からの支出です。payer_block_number がある行は、そのブロックの支出先からさらに先への支出（再委託、補助金の交付など）です。両方に当てはまる行もあります
    - 金額はありません。支出先ブロックの金額は review.expenditures の amount を、review_year・project_id・ブロック番号（payee_block_number = block_number）で合計します

    そのほかの注意は、このテーブルのガイドにあります。
  en: |-
    How the money of each budget project moved between payee blocks. Each row is one flow, which corresponds to one line in the "flow of funds" diagram of the review sheet.

    - Flows are for the fiscal year before review_year. Spending in fiscal 2025 is in the rows with review_year = 2026
    - Rows with from_ministry = true are payments from the ministry in charge of the project. Rows with payer_block_number are payments passed on by the payees of that block, such as subcontracts and subsidies. Some rows are both
    - There are no amounts here. To get the amount of a payee block, sum amount in review.expenditures by review_year, project_id, and block number (payee_block_number = block_number)

    Other notes are in the guide for this table.
primary_key: [review_year, line_number]
sources: [download-csv]
columns:
  - name: review_year
    title:
      ja: 事業年度
      en: Fiscal year
    description:
      ja: レビューシートの年度。2025 なら令和 7 年度の行政事業レビューのシート
      en: Fiscal year of the review sheet. 2025 means the administrative project review sheet for FY Reiwa 7
  - name: project_id
    title:
      ja: 予算事業 ID
      en: Budget project ID
    description:
      ja: RS システムが予算事業ごとに付ける ID。review.projects と review_year・project_id で結合できます
      en: ID the RS system assigns to each budget project. Can be joined with review.projects on review_year and project_id
    entity: jp.budget_project
  - name: line_number
    title:
      ja: 行番号
      en: Row number
    description:
      ja: 事業年度ごとの CSV の中の行の順番。CSV が新しくなると変わります
      en: Order of rows within the CSV for each fiscal year. Changes when the CSV is updated
  - name: payer_block_number
    title:
      ja: 支出元の支出先ブロック番号
      en: Payee block number of the spending source
    description:
      ja: お金を支払った側のブロックの記号（A、B、…）。担当の府省庁だけが支払った流れでは NULL
      en: Symbol of the block that paid the money (A, B, ...). NULL for flows paid only by the responsible ministry or agency
  - name: payee_block_number
    title:
      ja: 支出先の支出先ブロック番号
      en: Payee block number of the payee
    description:
      ja: お金を受け取った側のブロックの記号。review.expenditures の block_number に当たります
      en: Symbol of the block that received the money. Corresponds to block_number in review.expenditures
  - name: from_ministry
    title:
      ja: 担当組織からの支出
      en: Spending from the responsible organization
    description:
      ja: 事業を担当する府省庁からの支出なら true
      en: true if the expenditure is from the ministry or agency in charge of the project
  - name: notes
    title:
      ja: 資金の流れの補足情報
      en: Supplementary information on fund flows
    description:
      ja: 「再委託」「移替え」など、シートに書かれた補足
      en: Supplementary notes written on the sheet, such as "再委託" (subcontracting) and "移替え" (budget transfer)
  - name: source_sha256
    title:
      ja: 元のファイルの SHA-256
      en: SHA-256 of the source file
    description:
      ja: この行を読んだファイルの SHA-256 です。source_files の sha256 に当たります
      en: SHA-256 of the file from which this row was read. Corresponds to sha256 in source_files
---
# 支出先ブロックのつながり

予算事業のお金が、どの支出先ブロックからどの支出先ブロックへ流れたかの一覧です。1 行が 1 つの流れです。シートの「資金の流れ」の図の線に当たります。

- 支出の流れは、review_year の前の年度に支払ったものです。2025 年度の支出は review_year = 2026 の行にあります
- from_ministry が true の行は、事業を担当する府省庁からの支出です。payer_block_number がある行は、そのブロックの支出先からさらに先への支出（再委託、補助金の交付など）です。両方に当てはまる行もあります
- 金額はありません。支出先ブロックの金額は review.expenditures の amount を、review_year・project_id・ブロック番号（payee_block_number = block_number）で合計します
- 国の支出の総額を出すときは、府省庁から直接支出したブロックだけを合計します。すべてのブロックを合計すると、先へ支払われたお金を二重に数えます。直接のブロックは、from_ministry が true の流れがあり、payer_block_number のある流れが無いブロックです
- ほかの府省庁への移替えも府省庁からの支出として載ります。移替えの先の府省庁から自治体などへの支出は、別の流れの行です
- 同じブロックの組み合わせで、補足情報だけが違う行が複数あることがあります。金額と結合するときは、先にブロックごとに 1 行にまとめてください
- 流れの記載が無い支出先ブロックが、事業年度ごとに 90〜160 ほどあります
- 契約の行の無い支出先ブロックは、流れだけがここにあり、review.expenditures にはありません
