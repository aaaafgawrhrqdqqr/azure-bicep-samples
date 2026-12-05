variable "resource_group_name" {
  type    = string
  default = "rg-dp-demo"
}

# 公開鍵だけを渡す（秘密鍵は Terraform の外で作り、state に入れない）
variable "ssh_public_key" {
  type = string
}
