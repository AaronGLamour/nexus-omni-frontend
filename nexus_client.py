import os
import json
import urllib.request

NEXUS_API_URL = "https://aaronglamour.pythonanywhere.com/api/v1/data"
NEXUS_API_KEY = os.environ.get("NEXUS_API_KEY", "")

def log_activity(action: str, app: str = "Local Automation") -> bool:
    if not NEXUS_API_KEY:
        return False
    try:
        data = json.dumps({"action": action, "app": app}).encode("utf-8")
        req = urllib.request.Request(
            NEXUS_API_URL,
            data=data,
            headers={
                "Authorization": f"Bearer {NEXUS_API_KEY}",
                "Content-Type": "application/json"
            },
            method="POST"
        )
        with urllib.request.urlopen(req, timeout=5) as resp:
            return resp.status in (200, 201)
    except Exception:
        return False

if __name__ == "__main__":
    print("Secured & Connected:", log_activity("تأمين نظام المصادقة بمتغيرات البيئة", "Security Core"))
