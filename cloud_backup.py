import os, json, datetime, glob, urllib.request

url = "https://aaronglamour.pythonanywhere.com/api/v1/data"
key = os.environ.get("NEXUS_API_KEY", "")
backup_dir = r"C:\nexus_omni_app\backups"
os.makedirs(backup_dir, exist_ok=True)

if key:
    req = urllib.request.Request(url, headers={"Authorization": f"Bearer {key}"})
    with urllib.request.urlopen(req, timeout=10) as resp:
        data = resp.read().decode("utf-8")
        stamp = datetime.datetime.now().strftime("%Y%m%d_%H%M%S")
        filepath = os.path.join(backup_dir, f"nexus_backup_{stamp}.json")
        with open(filepath, "w", encoding="utf-8") as f:
            f.write(data)

# الاحتفاظ بآخر 7 نسخ فقط
for old in sorted(glob.glob(os.path.join(backup_dir, "*.json")))[:-7]:
    os.remove(old)
