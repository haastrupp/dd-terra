
resource "datadog_monitor" "this" {
  for_each = var.monitors

  name               = coalesce(each.value.name, each.key)
  type               = each.value.type
  query              = each.value.query
  message            = lookup(each.value, "message", null)
  priority           = lookup(each.value, "priority", null)
  escalation_message = lookup(each.value, "escalation_message", null)
  renotify_interval  = lookup(each.value, "renotify_interval", null)
  timeout_h          = lookup(each.value, "timeout_h", null)

  new_host_delay        = lookup(each.value, "new_host_delay", null)
  new_group_delay       = lookup(each.value, "new_group_delay", null)
  evaluation_delay      = lookup(each.value, "evaluation_delay", null)
  include_tags          = lookup(each.value, "include_tags", null)
  notify_no_data        = lookup(each.value, "notify_no_data", null)
  require_full_window   = lookup(each.value, "require_full_window", null)
  notify_audit          = lookup(each.value, "notify_audit", null)
  no_data_timeframe     = lookup(each.value, "no_data_timeframe", null)
  enable_logs_sample    = lookup(each.value, "enable_logs_sample", null)
  groupby_simple_monitor= lookup(each.value, "groupby_simple_monitor", null)
  restricted_roles      = lookup(each.value, "restricted_roles", null)

  tags = distinct(concat(
    local.common_tags,
    lookup(each.value, "tags", [])
  ))

  dynamic "thresholds" {
    for_each = contains(keys(each.value), "thresholds") ? [each.value.thresholds] : []
    content {
      critical          = lookup(thresholds.value, "critical", null)
      critical_recovery = lookup(thresholds.value, "critical_recovery", null)
      warning           = lookup(thresholds.value, "warning", null)
      warning_recovery  = lookup(thresholds.value, "warning_recovery", null)
      ok                = lookup(thresholds.value, "ok", null)
    }
  }

  dynamic "scheduling_options" {
    for_each = contains(keys(each.value), "scheduling_options") ? [each.value.scheduling_options] : []
    content {
      dynamic "evaluation_window" {
        for_each = contains(keys(scheduling_options.value), "evaluation_window") ? [scheduling_options.value.evaluation_window] : []
        content {
          evaluation_window_delay = lookup(evaluation_window.value, "evaluation_window_delay", null)
          hour_starts             = lookup(evaluation_window.value, "hour_starts", null)
          day_starts              = lookup(evaluation_window.value, "day_starts", null)
          month_starts            = lookup(evaluation_window.value, "month_starts", null)
        }
      }
    }
  }
}
