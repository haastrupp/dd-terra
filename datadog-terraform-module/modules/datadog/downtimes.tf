
resource "datadog_downtime" "this" {
  for_each = var.downtimes

  message            = lookup(each.value, "message", null)
  scope              = each.value.scope
  start              = lookup(each.value, "start", null)
  end                = lookup(each.value, "end", null)
  timezone           = lookup(each.value, "timezone", null)
  monitor_id         = lookup(each.value, "monitor_id", null)
  monitor_tags       = lookup(each.value, "monitor_tags", null)
  mute_first_recovery_notification = lookup(each.value, "mute_first_recovery_notification", null)
  notify_end_states  = lookup(each.value, "notify_end_states", null)
  notify_end_types   = lookup(each.value, "notify_end_types", null)

  dynamic "recurrence" {
    for_each = contains(keys(each.value), "recurrence") ? [each.value.recurrence] : []
    content {
      type      = recurrence.value.type
      period    = recurrence.value.period
      until_date = lookup(recurrence.value, "until_date", null)
      week_days  = lookup(recurrence.value, "week_days", null)
    }
  }
}
