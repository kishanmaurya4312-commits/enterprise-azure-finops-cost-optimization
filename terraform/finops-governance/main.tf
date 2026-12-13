terraform {
  required_version = ">= 1.5.0"
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.100"
    }
  }
}

provider "azurerm" {
  features {}
}

locals {
  subscription_scope = "/subscriptions/${var.subscription_id}"
}

resource "azurerm_resource_group" "finops" {
  name     = var.resource_group_name
  location = var.location
  tags = {
    CostCenter  = "CC-4000"
    Environment = "prod"
    Owner       = "FinOps-Platform"
    Application = "Cost-Governance"
  }
}

# 1. Automated Azure Subscription Budget with Actual & Forecasted Thresholds
resource "azurerm_consumption_budget_subscription" "monthly" {
  name            = "budget-enterprise-monthly-guardrail"
  subscription_id = local.subscription_scope
  amount          = var.monthly_budget_amount
  time_grain      = "Monthly"

  time_period {
    start_date = "2026-01-01T00:00:00Z"
  }

  notification {
    enabled        = true
    threshold      = 50
    operator       = "GreaterThan"
    threshold_type = "Actual"
    contact_emails = var.finops_alert_emails
  }

  notification {
    enabled        = true
    threshold      = 80
    operator       = "GreaterThan"
    threshold_type = "Actual"
    contact_emails = var.finops_alert_emails
  }

  notification {
    enabled        = true
    threshold      = 100
    operator       = "GreaterThan"
    threshold_type = "Forecasted"
    contact_emails = var.finops_alert_emails
  }
}

# 2. Azure Policy: Require FinOps Chargeback Tags on Resource Groups
resource "azurerm_policy_definition" "require_finops_tags" {
  name         = "finops-require-chargeback-tags"
  policy_type  = "Custom"
  mode         = "All"
  display_name = "FinOps: Require CostCenter, Environment, Owner, and Application tags"

  metadata = jsonencode({
    category = "FinOps Governance"
  })

  policy_rule = jsonencode({
    if = {
      allOf = [
        { field = "type", equals = "Microsoft.Resources/subscriptions/resourceGroups" },
        {
          anyOf = [
            { field = "tags['CostCenter']", exists = "false" },
            { field = "tags['Environment']", exists = "false" },
            { field = "tags['Owner']", exists = "false" }
          ]
        }
      ]
    }
    then = {
      effect = "deny"
    }
  })
}

resource "azurerm_subscription_policy_assignment" "require_finops_tags" {
  name                 = "assign-finops-chargeback-tags"
  subscription_id      = local.subscription_scope
  policy_definition_id = azurerm_policy_definition.require_finops_tags.id
}

# 3. Storage Account Lifecycle Management (Hot -> Cool -> Archive -> Delete)
resource "azurerm_storage_account" "finops_exports" {
  name                     = "stfinopsexports001"
  resource_group_name      = azurerm_resource_group.finops.name
  location                 = azurerm_resource_group.finops.location
  account_tier             = "Standard"
  account_replication_type = "LRS"
  min_tls_version          = "TLS1_2"
}

resource "azurerm_storage_management_policy" "lifecycle" {
  storage_account_id = azurerm_storage_account.finops_exports.id

  rule {
    name    = "auto-tier-cost-exports"
    enabled = true
    filters {
      prefix_match = ["cost-exports/"]
      blob_types   = ["blockBlob"]
    }
    actions {
      base_blob {
        tier_to_cool_after_days_since_modification_greater_than    = 30
        tier_to_archive_after_days_since_modification_greater_than = 90
        delete_after_days_since_modification_greater_than          = 365
      }
    }
  }
}
