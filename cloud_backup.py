import os, re, json, datetime, glob, urllib.request, urllib.error
from nexus_client import log_activity

# جمع كل الروابط المحتملة من ملفات المشروع ومسارات API القياسية
candidates = [
    "https://aaronglamour.pythonanywhere.com/api/records",
    "https://aaronglamour.pythonanywhere.com/api/logs",
    "https://aaronglamour.pythonanywhere.com/api/activities",
    "https://aaronglamour.pythonanywhere.com/api/v1/records",
    "https://aaronglamour.pythonanywhere.com/records",
    "https://aaronglamour.pythonanywhere.com/logs",
]

for path in [r"C:\nexus_omni_app\lib\main.dart", r"C:\nexus_omni_app\nexus_client.py"]:
    if os.path.exists(path):
        txt = open(path, "r", encoding="utf-8").read()
        for m in re.findall(r'["\'](/api/[^"\']+|https://aaronglamour\.pythonanywhere\.com[^"\']*)["\']', txt):
            full = m if m.startswith("http") else "https://aaronglamour.pythonanywhere.com" + m
            if full not in candidates:
                candidates.insert(0, full)

key = os.environ.get("NEXUS_API_KEY", "")
backup_dir = r"C:\nexus_omni_app\backups"
os.makedirs(backup_dir, exist_ok=True)

if key:
    for url in candidates:
        try:
            req = urllib.request.Request(url, headers={"Authorization": f"Bearer {key}"})
            with urllib.request.urlopen(req, timeout=8) as resp:
                raw = resp.read().decode("utf-8")
                parsed = json.loads(raw)
                records = parsed.get("data", parsed.get("logs", parsed.get("records", parsed))) if isinstance(parsed, dict) else parsed
                if isinstance(records, list):
                    print("SUCCESS URL:", url)
                    stamp = datetime.datetime.now().strftime("%Y%m%d_%H%M%S")
                    filepath = os.path.join(backup_dir, f"nexus_backup_{stamp}.json")
                    with open(filepath, "w", encoding="utf-8") as f:
                        f.write(raw)
                    log_activity(f"Verified Backup: {len(records)} records saved", "Backup Guard")
                    break
        except Exception:
            continue

for old in sorted(glob.glob(os.path.join(backup_dir, "*.json")))[:-7]:
    os.remove(old)
