import os, json, urllib.request
from collections import Counter
from nexus_client import log_activity

url = "https://aaronglamour.pythonanywhere.com/api/v1/data"
key = os.environ.get("NEXUS_API_KEY", "")

if key:
    req = urllib.request.Request(url, headers={"Authorization": f"Bearer {key}"})
    with urllib.request.urlopen(req, timeout=10) as resp:
        records = json.loads(resp.read().decode("utf-8"))
        if isinstance(records, dict):
            records = records.get("data", [])
        total = len(records)
        top = Counter(r.get("app", "Unknown") for r in records).most_common(1)
        top_app = f"{top[0][0]} ({top[0][1]})" if top else "None"
        log_activity(f"Daily Summary: Total Logs {total} | Top App: {top_app}", "Daily Digest")
