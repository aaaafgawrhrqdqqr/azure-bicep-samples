#!/bin/bash
# データ ディスクを CLI で追加する（ポータルで 1 本目を付けたあと、2 本目と 3 本目）
RG=rg-ddisk-demo
az vm disk attach -g $RG --vm-name vm-ddisk-01 --name vm-ddisk-01-data02 --new --size-gb 4 --sku StandardSSD_LRS -o none
# B1s はデータ ディスク 2 本までなので、3 本目は OperationNotAllowed で止まる
az vm disk attach -g $RG --vm-name vm-ddisk-01 --name vm-ddisk-01-data03 --new --size-gb 4 --sku StandardSSD_LRS -o none
