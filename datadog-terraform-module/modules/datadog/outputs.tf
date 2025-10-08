
output "monitor_ids" {
  value       = { for k, v in datadog_monitor.this : k => v.id }
  description = "Datadog monitor IDs keyed by input key."
}

output "dashboard_ids" {
  value       = { for k, v in datadog_dashboard_json.this : k => v.id }
  description = "Datadog dashboard IDs keyed by input key."
}

output "slo_ids" {
  value       = { for k, v in datadog_service_level_objective.this : k => v.id }
  description = "Datadog SLO IDs keyed by input key."
}

output "log_metric_names" {
  value       = keys(datadog_logs_metric.this)
  description = "Created log-based metric names."
}

output "downtime_ids" {
  value       = { for k, v in datadog_downtime.this : k => v.id }
  description = "Downtime IDs keyed by input key."
}

output "synthetics_http_ids" {
  value       = { for k, v in datadog_synthetics_test.http : k => v.public_id }
  description = "Synthetic HTTP test public IDs keyed by input key."
}
