import os, json, urllib.request
from collections import Counter
from nexus_client import log_activity

url = "https://aaronglamour.pythonanywhere.com/api/v1/records"
key = os.environ.get("NEXUS_API_KEY", "")

if key:
    req = urllib.request.Request(url, headers={"Authorization": f"Bearer {key}"})
    with urllib.request.urlopen(req, timeout=10) as resp:
        parsed = json.loads(resp.read().decode("utf-8"))
        records = parsed.get("data", parsed.get("logs", parsed.get("records", parsed))) if isinstance(parsed, dict) else parsed
        total = len(records)
        top = Counter(r.get("app", r.get("app_name", "Unknown")) for r in records).most_common(1)
        top_app = f"{top[0][0]} ({top[0][1]})" if top else "None"
        log_activity(f"Daily Summary: Total Logs {total} | Top App: {top_app}", "Daily Digest")
