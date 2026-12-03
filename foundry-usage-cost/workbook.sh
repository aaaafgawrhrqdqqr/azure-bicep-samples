LAW=$(az monitor log-analytics workspace show -g rg-mc-demo -n law-mc --query id -o tsv)
python -X utf8 make-workbook.py "$LAW"
SUB=$(az account show --query id -o tsv)
WB=$(python -c "import uuid;print(uuid.uuid4())")
az rest --method put --url "https://management.azure.com/subscriptions/$SUB/resourceGroups/rg-mc-demo/providers/Microsoft.Insights/workbooks/$WB?api-version=2023-06-01" --body @workbook.json --query "properties.displayName" -o tsv
