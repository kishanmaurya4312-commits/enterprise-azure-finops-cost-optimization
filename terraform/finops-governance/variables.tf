variable "subscription_id" {
  type        = string
  description = "Target Azure Subscription ID for FinOps governance."
}

variable "resource_group_name" {
  type        = string
  description = "Resource group hosting FinOps storage & automation resources."
  default     = "rg-finops-governance-prod"
}

variable "location" {
  type        = string
  default     = "eastus2"
}

variable "monthly_budget_amount" {
  type        = number
  description = "Monthly Azure budget ceiling in USD."
  default     = 25000
}

variable "finops_alert_emails" {
  type        = list(string)
  description = "Distribution list for budget and anomaly alerts."
  default     = ["finops-leads@enterprise-prod.example.com"]
}

variable "required_tags" {
  type        = list(string)
  default     = ["CostCenter", "Environment", "Owner", "Application"]
}
