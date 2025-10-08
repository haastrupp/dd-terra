
resource "datadog_service_level_objective" "this" {
  for_each = var.slos

  name        = coalesce(each.value.name, each.key)
  type        = each.value.type
  description = lookup(each.value, "description", null)
  tags        = distinct(concat(local.common_tags, lookup(each.value, "tags", [])))

  threshold {
    timeframe = each.value.threshold.timeframe
    target    = each.value.threshold.target
    warning   = lookup(each.value.threshold, "warning", null)
  }

  monitor_ids = lookup(each.value, "monitor_ids", null)

  query {
    numerator   = lookup(each.value, "numerator", null)
    denominator = lookup(each.value, "denominator", null)
  }
}
