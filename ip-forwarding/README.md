# NVAのIP転送（NICとOS）を確かめる

ブログ記事「AzureのIP転送とは｜NVAで通信が捨てられる原因」の検証に使ったファイルです。

| ファイル | 内容 |
|---|---|
| main.bicep | 送信元（vm-a）、NVA（vm-nva）、宛先（vm-b）の3台（B1s）と、行きと帰りをNVAに向けるルートテーブル |
| case.sh | NICのIP転送とOSのip_forwardを切り替え、NVAでtcpdumpしながらvm-aからvm-bへpingする |

```bash
ssh-keygen -q -t ed25519 -N '' -f ./key-ipfw
az group create -n rg-ipfw-demo -l japaneast
az deployment group create -g rg-ipfw-demo -f main.bicep -p sshPublicKey="$(cat key-ipfw.pub)"

# NIC / OS の組み合わせを試す
./case.sh false 0 c1
./case.sh true  0 c2
./case.sh false 1 c3
./case.sh true  1 c4

# OSの設定を再起動後も残す（NVAの中で）
echo net.ipv4.ip_forward=1 | sudo tee /etc/sysctl.d/99-ip-forward.conf
sudo sysctl --system

# 終わったら消す（VMは1台あたり1時間数円）
az group delete -n rg-ipfw-demo --yes
```

公開IPは付けていません。VMの中のコマンドは `az vm run-command invoke` で実行します。
