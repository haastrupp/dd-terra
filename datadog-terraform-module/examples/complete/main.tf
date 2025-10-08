
terraform {
  required_version = ">= 1.4.0"
  required_providers {
    datadog = {
      source  = "DataDog/datadog"
      version = ">= 3.40.0"
    }
  }
}

provider "datadog" {
  # Recommended: set DD_API_KEY and DD_APP_KEY via environment variables
  # Or explicitly:
  # api_key = var.dd_api_key
  # app_key = var.dd_app_key
  # api_url = "https://api.datadoghq.com" # or eu/other site
}

module "datadog" {
  source = "../../modules/datadog"

  tags = {
    env  = "prod"
    team = "platform"
  }

  monitors = {
    cpu_high = {
      name  = "High CPU - web (prod)"
      type  = "metric alert"
      query = "avg(last_5m):avg:system.cpu.user{env:prod,service:web} > 80"
      message = "CPU high on prod web. @slack-platform-alerts"
      tags     = ["service:web","env:prod"]
      priority = 1
      thresholds = { critical = 80, warning = 70 }
      include_tags = true
    }

    http_errors = {
      name  = "HTTP 5xx rate - web (prod)"
      type  = "query alert"
      query = "sum(last_5m):sum:trace.http.server.errors{env:prod,service:web}.as_rate() > 5"
      message = "Elevated 5xx rate. Triage immediately. @pagerduty"
      tags  = ["service:web","env:prod"]
      thresholds = { critical = 5, warning = 2 }
    }
  }

  dashboards_json = {
    web_overview = jsonencode({
      title       = "Web Service Overview (prod)"
      description = "Key golden signals"
      layout_type = "ordered"
      widgets     = [
        {
          definition = {
            type   = "timeseries"
            title  = "Requests per second"
            requests = [{
              response_format = "timeseries"
              queries = [{
                query = "sum:trace.http.server.request{env:prod,service:web}.as_rate()"
                data_source = "metrics"
                name = "reqs"
              }]
            }]
          }
        }
      ]
    })
  }

  slos = {
    web_availability = {
      type        = "monitor"
      name        = "Web availability (30d)"
      tags        = ["service:web","env:prod"]
      threshold   = { timeframe = "30d", target = 99.9, warning = 99.95 }
      monitor_ids = [] # fill with monitor IDs after first apply or via data reference
    }
  }

  log_metrics = {
    request_duration_p50 = {
      name = "web.request.duration.p50"
      compute = { aggregation_type = "distribution", path = "@duration" }
      filter  = { query = "service:web env:prod" }
      group_by = [{ path = "http.status_code" }]
    }
  }

  downtimes = {
    weekly_maint = {
      message   = "Weekly maintenance window"
      scope     = ["env:prod"]
      timezone  = "UTC"
      start     = 1736035200 # 2025-01-05 00:00:00 UTC
      end       = 1736038800 # +1 hour
      recurrence = { type = "weeks", period = 1, week_days = ["Sunday"] }
    }
  }

  synthetics_http = {
    homepage = {
      name = "Homepage"
      request_definition = { url = "https://example.com", method = "GET" }
      assertions = [{ type = "statusCode", operator = "is", target = 200 }]
      locations  = ["aws:us-east-2", "aws:eu-west-1"]
      options_list = { tick_every = 300, monitor_priority = 2 }
      tags = ["service:web","env:prod"]
    }
  }
}
