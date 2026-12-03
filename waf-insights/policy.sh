az network application-gateway waf-policy policy-setting update -g rg-wafi-demo --policy-name wafpol-wafi --mode Prevention --state Enabled --request-body-check true -o none
az network application-gateway waf-policy show -g rg-wafi-demo -n wafpol-wafi --query "policySettings.{mode:mode,state:state}" -o tsv
