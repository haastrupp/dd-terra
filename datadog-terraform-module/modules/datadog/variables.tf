
variable "tags" {
  description = "Key/value tags automatically applied to all resources (e.g., team, env)."
  type        = map(string)
  default     = {}
}

variable "monitors" {
  description = <<EOT
Map of Datadog monitors. Keys are stable IDs; values follow the datadog_monitor schema.
Example:
{
  cpu_high = {
    name  = "High CPU"
    type  = "metric alert"
    query = "avg(last_5m):avg:system.cpu.user{env:prod,service:web} > 80"
    message = "CPU high @slack-yourteam"
    tags = ["service:web","env:prod"]
    thresholds = { critical = 80, warning = 70 }
  }
}
EOT
  type    = map(any)
  default = {}
}

variable "dashboards_json" {
  description = "Map of dashboard JSON payloads (pass the full JSON string)."
  type        = map(string)
  default     = {}
}

variable "slos" {
  description = <<EOT
Map of SLOs. For 'metric' SLOs, provide numerator/denominator.
For 'monitor' SLOs, provide monitor_ids.
Example:
{
  web_availability = {
    type = "monitor"
    name = "Web availability"
    tags = ["service:web","env:prod"]
    threshold = { timeframe = "30d", target = 99.9, warning = 99.95 }
    monitor_ids = [datadog_monitor.this["http_errors"].id]
  }
}
EOT
  type    = map(any)
  default = {}
}

variable "log_metrics" {
  description = <<EOT
Map of log-based metrics.
Example:
{
  request_duration_ms_p50 = {
    name = "request.duration.ms.p50"
    compute = { aggregation_type = "distribution", path = "@duration" }
    filter  = { query = "service:web env:prod" }
    group_by = [{ path = "http.status_code" }]
  }
}
EOT
  type    = map(any)
  default = {}
}

variable "downtimes" {
  description = <<EOT
Map of scheduled downtimes.
Example:
{
  nightly_maint = {
    message = "Nightly maintenance"
    scope   = ["env:prod"]
    recurrence = { type = "days", period = 1 }
    start = 1735707600
    end   = 1735714800
  }
}
EOT
  type    = map(any)
  default = {}
}

variable "synthetics_http" {
  description = <<EOT
Map of simple HTTP synthetic tests.
Example:
{
  homepage = {
    name = "Homepage health"
    request_definition = { url = "https://example.com", method = "GET" }
    assertions = [{ type = "statusCode", operator = "is", target = 200 }]
    locations  = ["aws:us-east-2","aws:eu-west-1"]
    options_list = { tick_every = 300, monitor_priority = 2 }
    tags = ["service:web","env:prod"]
  }
}
EOT
  type    = map(any)
  default = {}
}
