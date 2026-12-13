output "budget_id" {
  value = azurerm_consumption_budget_subscription.monthly.id
}

output "finops_policy_assignment_id" {
  value = azurerm_subscription_policy_assignment.require_finops_tags.id
}

output "storage_lifecycle_policy_id" {
  value = azurerm_storage_management_policy.lifecycle.id
}
