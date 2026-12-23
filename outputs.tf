output "resource_group_name" {
  value = azurerm_resource_group.main.name
}

output "log_analytics_workspace_name" {
  value = azurerm_log_analytics_workspace.main.name
}

output "action_group_name" {
  value = azurerm_monitor_action_group.email_alerts.name
}

output "budget_name" {
  value = azurerm_consumption_budget_subscription.main.name
}

output "logic_app_name" {
  value = azurerm_logic_app_workflow.cost_alert.name
}

output "logic_app_id" {
  description = "Full resource ID of the Logic App. Used when adding it to the action group."
  value       = azurerm_logic_app_workflow.cost_alert.id
}