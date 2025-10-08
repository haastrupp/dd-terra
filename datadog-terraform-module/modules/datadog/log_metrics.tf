
resource "datadog_logs_metric" "this" {
  for_each = var.log_metrics

  compute {
    aggregation_type   = each.value.compute.aggregation_type
    path               = lookup(each.value.compute, "path", null)
    include_percentiles = lookup(each.value.compute, "include_percentiles", null)
  }

  filter {
    query = lookup(each.value.filter, "query", null)
  }

  name = coalesce(each.value.name, each.key)

  dynamic "group_by" {
    for_each = lookup(each.value, "group_by", [])
    content {
      path = group_by.value.path
      tag  = lookup(group_by.value, "tag", null)
    }
  }
}
