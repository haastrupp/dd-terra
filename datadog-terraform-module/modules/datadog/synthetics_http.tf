
resource "datadog_synthetics_test" "http" {
  for_each = var.synthetics_http

  type    = "api"
  subtype = "http"
  name    = coalesce(each.value.name, each.key)
  tags    = distinct(concat(local.common_tags, lookup(each.value, "tags", [])))

  request_definition {
    method  = lookup(each.value.request_definition, "method", "GET")
    url     = each.value.request_definition.url
    body    = lookup(each.value.request_definition, "body", null)
    timeout = lookup(each.value.request_definition, "timeout", null)
    dynamic "headers" {
      for_each = lookup(each.value.request_definition, "headers", {}) != {} ? [each.value.request_definition.headers] : []
      content {
        # headers map is provided via 'request_headers' below
      }
    }
  }

  request_headers = lookup(each.value, "request_headers", null)
  locations       = coalesce(each.value.locations, ["aws:us-east-2"])
  status          = lookup(each.value, "status", "live")

  dynamic "assertions" {
    for_each = lookup(each.value, "assertions", [])
    content {
      type     = assertions.value.type
      operator = assertions.value.operator
      property = lookup(assertions.value, "property", null)
      target   = lookup(assertions.value, "target", null)
    }
  }

  options_list {
    tick_every  = lookup(each.value.options_list, "tick_every", 300)
    retry {
      count    = lookup(each.value.options_list, "retry_count", 1)
      interval = lookup(each.value.options_list, "retry_interval", 300)
    }
    follow_redirects     = lookup(each.value.options_list, "follow_redirects", true)
    min_failure_duration = lookup(each.value.options_list, "min_failure_duration", 0)
    min_location_failed  = lookup(each.value.options_list, "min_location_failed", 1)
    monitor_name         = lookup(each.value.options_list, "monitor_name", null)
    monitor_priority     = lookup(each.value.options_list, "monitor_priority", null)
    monitor_options {
      renotify_interval = lookup(each.value.options_list, "renotify_interval", null)
    }
  }
}
