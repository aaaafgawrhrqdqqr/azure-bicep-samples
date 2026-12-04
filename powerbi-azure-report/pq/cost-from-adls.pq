// Power BI サービス（Web）の「新しい項目」⇒「セマンティック モデル」⇒「データの取得」⇒「空のクエリ」に貼る M の例。
// Azure Data Lake Storage Gen2 コネクタで、コストのエクスポート（パーティション分割された CSV）をまとめて読む。
// <storage> はストレージ アカウント名。コネクタはコンテナーまでの URL だけをサポートする（サブフォルダーは不可）。
let
    Source   = AzureStorage.DataLake("https://<storage>.dfs.core.windows.net/costexports"),
    CsvOnly  = Table.SelectRows(Source, each [Extension] = ".csv"),
    Parsed   = Table.AddColumn(CsvOnly, "Data", each Table.PromoteHeaders(
                   Csv.Document([Content], [Delimiter = ",", Encoding = 65001, QuoteStyle = QuoteStyle.Csv]),
                   [PromoteAllScalars = true])),
    Combined = Table.Combine(Parsed[Data]),
    // date は MM/DD/YYYY なので en-US で変換する。金額は 10 進数（整数にすると小数が落ちる）
    Typed    = Table.TransformColumnTypes(Combined, {
                   {"date", type date}, {"costInBillingCurrency", type number}, {"quantity", type number}}, "en-US")
in
    Typed
// 列名は 2026-12 に 検証したサブスクリプション（ActualCost、dataVersion 2021-10-01）で出たもの。契約の種類で変わることがある
