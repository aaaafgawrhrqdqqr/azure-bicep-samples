// 複数のファイルで使う型と関数
@export()
@description('環境の名前')
type environmentType = 'dev' | 'prod'

@export()
@description('作るコンテナーの設定')
type containerType = {
  @description('コンテナー名（小文字）')
  name: string
  @description('公開アクセス（既定は None）')
  publicAccess: ('None' | 'Blob')?
}

@export()
@description('リソース名を「種類の略称-アプリ名-環境-一意の文字列」で作る')
func resourceName(abbreviation string, appName string, env string, seed string) string =>
  toLower('${abbreviation}-${appName}-${env}-${take(uniqueString(seed), 5)}')
