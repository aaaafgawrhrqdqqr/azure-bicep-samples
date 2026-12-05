#!/bin/bash
# インストールの履歴（1 回限り・スケジュール）を Resource Graph で見る
az graph query -q "patchinstallationresources
| where type =~ 'microsoft.compute/virtualmachines/patchinstallationresults' and id contains 'rg-um-demo'
| project vm=tostring(split(id,'/')[8]), startedBy=tostring(properties.startedBy), status=tostring(properties.status),
  start=todatetime(properties.startDateTime), end=todatetime(properties.lastModifiedDateTime),
  installed=toint(properties.installedPatchCount), failed=toint(properties.failedPatchCount),
  pending=toint(properties.pendingPatchCount), reboot=tostring(properties.rebootStatus),
  mrid=tostring(properties.maintenanceRunId)
| order by start asc" --query data -o table
