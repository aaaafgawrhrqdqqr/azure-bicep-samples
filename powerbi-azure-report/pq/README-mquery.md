# Log Analytics から出した M クエリ（Power BI Desktop 用）

Log Analytics の「エクスポート」⇒「Power BI (M クエリとして)」で、`PowerBIQuery.txt` がダウンロードされる。
中身は `Web.Contents("https://api.loganalytics.io/v1/workspaces/<ワークスペース ID>/query", ...)` を呼ぶ M。

- Power BI Desktop：「データを取得」⇒「空のクエリ」⇒「詳細エディター」に貼る
- Excel：「データ」⇒「データの取得」⇒「その他のソース」⇒「空のクエリ」⇒「詳細エディター」に貼る

ワークスペース ID が入るので、ファイルを共有するときは注意。
