az network application-gateway waf-policy create -g rg-wafi-demo -n wafpol-priv -o none
az network application-gateway waf-policy policy-setting update -g rg-wafi-demo --policy-name wafpol-priv --mode Prevention --state Enabled --request-body-check true -o none
az network application-gateway waf-policy show -g rg-wafi-demo -n wafpol-priv --query "policySettings.{mode:mode,state:state}" -o tsv
