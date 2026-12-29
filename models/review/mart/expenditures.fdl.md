---
$schema: https://fdl.queria.io/schemas/table/v1.json
table: review.expenditures
title:
  ja: 支出先
  en: Payees
description:
  ja: '予算事業の支出先と契約です。1 行が 1 事業の 1 支出先の 1 契約です。金額の単位は円です。


    - 支出先と金額は、review_year の前の年度に支払ったものです。2025 年度の支出は review_year = 2026 の行にあります

    - 支出先はシートの支出先ブロック（A、B、…）ごとにまとめられています。ブロックと支出先の値（block_*・supplier_*）は、同じブロック・支出先の契約の行に同じ値が入ります。支出先が受け取った額は
    amount の合計です

    - 事業や国全体の支出額を出すときは、府省庁から直接支出したブロックだけを合計してください。先へ支払われたお金（再委託など）も別のブロックの行にあるので、すべてを合計すると二重に数えます。直接かどうかは
    review.block_flows で分かります


    そのほかの注意は、このテーブルのガイドにあります。'
  en: 'Payees and contracts of budget projects. Each row is one contract with one
    payee of one project. Amounts are in yen.


    - Payees and amounts are for the fiscal year before review_year. Spending in fiscal
    2025 is in the rows with review_year = 2026

    - Payees are grouped by the payee blocks (A, B, ...) in the sheet. Block and payee
    values (block_*, supplier_*) are repeated on the rows of contracts of the same
    block and payee. The amount a payee received is the sum of amount

    - To total the spending of a project or of the government, sum only the blocks
    paid directly by the ministry. Money passed on to others, such as subcontracts,
    is recorded in the rows of another block, so summing all rows counts it twice.
    review.block_flows shows which blocks are direct


    Other notes are in the guide for this table.'
primary_key:
- review_year
- line_number
sources:
- download-csv
columns:
- name: review_year
  title:
    ja: 事業年度
    en: Fiscal year
  description:
    ja: レビューシートの年度。2025 なら令和 7 年度の行政事業レビューのシート
    en: Fiscal year of the review sheet. 2025 means the administrative project review
      sheet for FY Reiwa 7
- name: project_id
  title:
    ja: 予算事業 ID
    en: Budget project ID
  description:
    ja: RS システムが予算事業ごとに付ける ID。review.projects と review_year・project_id で結合できます
    en: ID the RS system assigns to each budget project. Can be joined with review.projects
      on review_year and project_id
  entity: jp.budget_project
- name: line_number
  title:
    ja: 行番号
    en: Row number
  description:
    ja: 事業年度ごとの CSV の中の行の順番。CSV が新しくなると変わります
    en: Order of rows within the CSV for each fiscal year. Changes when the CSV is
      updated
- name: block_number
  title:
    ja: 支出先ブロック番号
    en: Payee block number
  description:
    ja: シートの資金の流れの図のブロックの記号（A、B、…）
    en: Symbol of the block in the money flow diagram of the sheet (A, B, ...)
- name: block_name
  title:
    ja: 支出先ブロック名
    en: Payee block name
- name: block_supplier_count
  title:
    ja: 支出先の数
    en: Number of payees
  description:
    ja: ブロックの支出先の数
    en: Number of payees in the block
- name: block_role
  title:
    ja: 事業を行う上での役割
    en: Role in carrying out the project
  description:
    ja: ブロックの支出先が事業の中で行うこと
    en: What the block's payees do within the project
- name: block_amount
  title:
    ja: ブロックの合計支出額
    en: Total expenditure of the block
- name: supplier_name
  title:
    ja: 支出先名
    en: Payee name
- name: legal_entity_number
  title:
    ja: 法人番号
    en: Corporate number
  description:
    ja: 国税庁の法人番号（13 桁）。シートの値の検査用数字が合わないときと、法人番号の無い支出先は NULL
    en: National Tax Agency corporate number (13 digits). NULL when the check digit
      of the number on the sheet is wrong or the payee has no corporate number
  entity: jp.legal_entity
- name: reported_legal_entity_number
  title:
    ja: シートの法人番号
    en: Corporate number on the sheet
  description:
    ja: レビューシートに書かれた法人番号の値のまま。9999999999999 は法人番号の無い支出先
    en: The corporate number exactly as written on the review sheet. 9999999999999
      marks a payee without a corporate number
- name: address
  title:
    ja: 所在地
    en: Location
- name: corporate_kind
  title:
    ja: 法人種別
    en: Corporation type
  description:
    ja: 国税庁の法人番号の法人種別のコード（101 国の機関、201 地方公共団体、301 株式会社、302 有限会社、305 合同会社、399 その他の設立登記法人、401
      外国会社等、499 その他）
    en: Code for the corporate type in the National Tax Agency corporate number system
      (101 national government organ, 201 local government, 301 stock company (kabushiki
      kaisha), 302 limited company (yugen kaisha), 305 limited liability company (godo
      kaisha), 399 other registered corporation, 401 foreign company, etc., 499 other)
- name: other_suppliers
  title:
    ja: その他支出先
    en: Other payees
  description:
    ja: 支出先を「その他」にまとめた行なら true
    en: true for rows that combine payees into "その他" (Other)
- name: supplier_amount
  title:
    ja: 支出先の合計支出額
    en: Total amount spent on the payee
- name: contract_summary
  title:
    ja: 契約概要
    en: Contract summary
- name: amount
  title:
    ja: 金額
    en: Amount
  description:
    ja: 契約の支出額
    en: Contract expenditure amount
- name: contract_method
  title:
    ja: 契約方式等
    en: Contract method, etc.
  description:
    ja: 一般競争契約（最低価格）、随意契約（少額）、補助金等交付など
    en: General competitive contract (lowest price), negotiated contract (small amount),
      grant of subsidies, etc.
  dimension: categorical
- name: contract_method_detail
  title:
    ja: 具体的な契約方式等
    en: Specific contract method, etc.
  description:
    ja: 契約方式等の具体的な内容（再委託、特命随意契約など）
    en: Specific details of the contracting method, etc. (subcontracting, specified
      negotiated contract, etc.)
- name: bidder_count
  title:
    ja: 入札者数
    en: Number of bidders
  description:
    ja: 入札者数または応募者数
    en: Number of bidders or applicants
- name: winning_bid_rate
  title:
    ja: 落札率
    en: Winning bid rate
  description:
    ja: パーセント。シートの値のまま
    en: Percent. The value as on the sheet
- name: single_bid_reason
  title:
    ja: 一者応札・一者応募又は競争性のない随意契約となった理由及び改善策
    en: Reason for single bid, single application or non-competitive negotiated contract,
      and improvement measures
  description:
    ja: シートの項目名は「一者応札・一者応募又は競争性のない随意契約となった理由及び改善策（支出額10億円以上）」
    en: The item name on the sheet is "一者応札・一者応募又は競争性のない随意契約となった理由及び改善策（支出額10億円以上）"
      (reasons for single bids, single applications, or non-competitive negotiated
      contracts, and improvement measures (expenditure of 1 billion yen or more))
- name: other_contracts
  title:
    ja: その他の契約
    en: Other contracts
  description:
    ja: 契約を「その他」にまとめた行なら true
    en: true if the row groups contracts into "その他" (other)
- name: source_sha256
  title:
    ja: 元のファイルの SHA-256
    en: SHA-256 of the source file
  description:
    ja: この行を読んだファイルの SHA-256 です。source_files の sha256 に当たります
    en: SHA-256 of the file from which this row was read. Corresponds to sha256 in
      source_files
---
# 支出先

予算事業の支出先と契約です。1 行が 1 事業の 1 支出先の 1 契約です。金額の単位は円です。

- 支出先と金額は、review_year の前の年度に支払ったものです。2025 年度の支出は review_year = 2026 の行にあります
- 支出先はシートの支出先ブロック（A、B、…）ごとにまとめられています。ブロックと支出先の値（block_*・supplier_*）は、同じブロック・支出先の契約の行に同じ値が入ります。支出先が受け取った額は amount の合計です
- 事業や国全体の支出額を出すときは、府省庁から直接支出したブロックだけを合計してください。先へ支払われたお金（再委託など）も別のブロックの行にあるので、すべてを合計すると二重に数えます。直接かどうかは review.block_flows で分かります
- 金額はシートの値のままです。事業の予算の何百倍にもなる値など、入力の誤りと思われるものも直していません。review.budgets の執行額（budget_year = review_year - 1）と比べると見つけられます
- legal_entity_number は国税庁の法人番号です。シートの値が 13 桁で、検査用数字（1 桁目）が合うものだけを入れています。法人番号の無い支出先（個人、「その他」にまとめた支出先など）は NULL です
- reported_legal_entity_number はシートに書かれた法人番号の値のままです。法人番号の無い支出先を表す 9999999999999 や、桁や検査用数字の合わない値もここに残しています
- winning_bid_rate（落札率）と bidder_count（入札者数）はシートの値のままです。入力の誤りと思われる値（落札率が 100 を大きく超えるなど）も直していません
- 契約の行の無い支出先ブロックは含みません
