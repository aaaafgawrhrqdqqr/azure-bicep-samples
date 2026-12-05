#!/usr/bin/env bash
# ② 接続モニターを作る（テスト グループ 2 つ：VM 間の TCP 22 と、外の learn.microsoft.com への HTTPS）
set -e; . ./env.sh
VMA=$RGID/providers/Microsoft.Compute/virtualMachines/vm-cn-a
VMB=$RGID/providers/Microsoft.Compute/virtualMachines/vm-cn-b
python - "$LOC" "$VMA" "$VMB" "$LAWID" > cm.body.json <<'PY'
import json, sys
loc, vma, vmb, law = sys.argv[1:]
print(json.dumps({
  "location": loc,
  "properties": {
    "endpoints": [
      {"name": "vm-cn-a", "type": "AzureVM", "resourceId": vma},
      {"name": "vm-cn-b", "type": "AzureVM", "resourceId": vmb},
      {"name": "ms-learn", "type": "ExternalAddress", "address": "learn.microsoft.com"}
    ],
    "testConfigurations": [
      {"name": "tcp-22", "protocol": "Tcp", "testFrequencySec": 30,
       "tcpConfiguration": {"port": 22, "disableTraceRoute": False},
       "successThreshold": {"checksFailedPercent": 5, "roundTripTimeMs": 100}},
      {"name": "https-443", "protocol": "Http", "testFrequencySec": 30,
       "httpConfiguration": {"port": 443, "method": "Get", "path": "/", "preferHTTPS": True,
                             "validStatusCodeRanges": ["2xx", "3xx"]},
       "successThreshold": {"checksFailedPercent": 5, "roundTripTimeMs": 500}}
    ],
    "testGroups": [
      {"name": "tg-vm", "sources": ["vm-cn-a"], "destinations": ["vm-cn-b"], "testConfigurations": ["tcp-22"]},
      {"name": "tg-web", "sources": ["vm-cn-a"], "destinations": ["ms-learn"], "testConfigurations": ["https-443"]}
    ],
    "outputs": [{"type": "Workspace", "workspaceSettings": {"workspaceResourceId": law}}]
  }
}))
PY
az rest --method put --url "https://management.azure.com$CMID?api-version=$API" \
  --body @cm.body.json --query "properties.{state:provisioningState,status:connectionMonitorType}" -o tsv
