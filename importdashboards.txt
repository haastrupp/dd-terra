#!/usr/bin/env python3
"""
Automates importing all Datadog dashboards into Terraform state
for a consuming repo that uses a remote Datadog module.

Run from the root of the consuming repo (where main.tf lives).
"""

import os
import subprocess
import json
import requests
from pathlib import Path

# ---------------------------------------------------------------------
# CONFIGURATION
# ---------------------------------------------------------------------
API_KEY = os.getenv("DD_API_KEY")
APP_KEY = os.getenv("DD_APP_KEY")
BASE_URL = os.getenv("DD_API_URL", "https://api.datadoghq.com/api/v1")

# Relative to *this consuming repo*
DASHBOARD_DIR = Path("dashboards")  # local folder for JSON exports
MODULE_PATH = "module.datadog.datadog_dashboard_json.this"  # matches module name in main.tf

# ---------------------------------------------------------------------
# VALIDATION
# ---------------------------------------------------------------------
if not API_KEY or not APP_KEY:
    raise SystemExit("❌ Please set DD_API_KEY and DD_APP_KEY environment variables.")

DASHBOARD_DIR.mkdir(parents=True, exist_ok=True)

headers = {
    "DD-API-KEY": API_KEY,
    "DD-APPLICATION-KEY": APP_KEY,
    "Content-Type": "application/json",
}

# ---------------------------------------------------------------------
# FETCH AND IMPORT DASHBOARDS
# ---------------------------------------------------------------------
print("📡 Fetching all Datadog dashboards...")
resp = requests.get(f"{BASE_URL}/dashboard", headers=headers)
resp.raise_for_status()
dashboards = resp.json().get("dashboards", [])
print(f"✅ Found {len(dashboards)} dashboards")

for dash in dashboards:
    dash_id = dash["id"]
    title = dash["title"]
    safe_name = (
        title.lower()
        .replace(" ", "_")
        .replace("/", "_")
        .replace(":", "_")
        .replace(".", "_")
    )
    json_path = DASHBOARD_DIR / f"{safe_name}.json"

    print(f"\n🧩 Processing: {title}")

    # Get full JSON definition
    detail = requests.get(f"{BASE_URL}/dashboard/{dash_id}", headers=headers)
    detail.raise_for_status()
    dash_json = detail.json()

    # Remove unneeded fields
    for k in ["id", "author_handle", "url", "created_at", "modified_at"]:
        dash_json.pop(k, None)

    # Save JSON file locally
    with open(json_path, "w") as f:
        json.dump(dash_json, f, indent=2)
    print(f"   📄 Saved -> {json_path}")

    # Terraform import (run from consuming repo)
    tf_address = f'{MODULE_PATH}["{safe_name}"]'
    cmd = ["terraform", "import", tf_address, dash_id]
    print(f"   🔄 Importing into state: {tf_address}")
    subprocess.run(cmd, check=False)

print("\n🎉 All dashboards exported & imported successfully!")
print("💾 JSONs saved under:", DASHBOARD_DIR.resolve())
print("🪣 Terraform module path used:", MODULE_PATH)
