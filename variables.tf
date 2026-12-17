variable "sql_admin_password" {
  type      = string
  sensitive = true
}

variable "vm_admin_password" {
  type      = string
  sensitive = true
}

variable "slack_webhook_url" {
  type      = string
  sensitive = true
}
variable "function_webhook_url" {
  type      = string
  sensitive = true
}