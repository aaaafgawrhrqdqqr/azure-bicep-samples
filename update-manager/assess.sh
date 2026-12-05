#!/bin/bash
# その場の評価（ポータルの「更新プログラムの確認」と同じ）を CLI で行う
az vm assess-patches -g rg-um-demo -n vm-um-win --query "{status:status, critical:criticalAndSecurityPatchCount, other:otherPatchCount}" -o json
az vm assess-patches -g rg-um-demo -n vm-um-lnx --query "{status:status, critical:criticalAndSecurityPatchCount, other:otherPatchCount}" -o json
