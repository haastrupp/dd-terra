
# Datadog Terraform Module

A production-ready Terraform module to manage core Datadog assets:

- Monitors
- Dashboards (via `datadog_dashboard_json`)
- Service Level Objectives (SLOs)
- Log-based metrics
- Downtimes
- Simple HTTP Synthetic tests (optional)

## Requirements

- Terraform >= 1.4
- Datadog provider >= 3.40.0
- Environment variables set (recommended): `DD_API_KEY`, `DD_APP_KEY`

## Usage

See `examples/complete/main.tf` for a working example. Quick start:

```hcl
provider "datadog" {}

module "datadog" {
  source = "../modules/datadog"

  tags = { env = "prod", team = "platform" }
  monitors = {
    cpu_high = {
      name  = "High CPU"
      type  = "metric alert"
      query = "avg(last_5m):avg:system.cpu.user{env:prod,service:web} > 80"
      thresholds = { critical = 80, warning = 70 }
    }
  }
}
```

Apply with:

```bash
export DD_API_KEY=...
export DD_APP_KEY=...
terraform init
terraform apply
```

## Notes

- Keys in the input maps act as stable resource IDs—rename with care.
- Dashboards use JSON passthrough so you can version the exact payload from Datadog.
- If SLOs reference monitors created in the same run, wire them using `module.datadog.monitor_ids` after the first apply or use `-target` for bootstrapping.
- Extend easily: copy the `for_each` pattern to add more assets (browser synthetics, notebooks, RUM, roles/users).
