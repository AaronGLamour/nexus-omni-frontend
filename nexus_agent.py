import os, shutil, ctypes, time, urllib.request
from nexus_client import log_activity

class MEMORYSTATUSEX(ctypes.Structure):
    _fields_ = [("dwLength", ctypes.c_ulong), ("dwMemoryLoad", ctypes.c_ulong), ("ullTotalPhys", ctypes.c_ulonglong), ("ullAvailPhys", ctypes.c_ulonglong), ("ullTotalPageFile", ctypes.c_ulonglong), ("ullAvailPageFile", ctypes.c_ulonglong), ("ullTotalVirtual", ctypes.c_ulonglong), ("ullAvailVirtual", ctypes.c_ulonglong), ("sullAvailExtendedVirtual", ctypes.c_ulonglong)]

def notify_windows(title, msg):
    ctypes.windll.user32.MessageBoxW(0, msg, title, 0x30)

def check_all():
    # 1. فحص استمرارية الخادم السحابي
    url = "https://aaronglamour.pythonanywhere.com/"
    try:
        t0 = time.time()
        with urllib.request.urlopen(url, timeout=10) as r:
            ms = int((time.time() - t0) * 1000)
            server_ok = (r.status == 200)
    except Exception as e:
        server_ok = False
        notify_windows("Nexus Omni Alert", f"Cloud Server Unreachable!\nCheck PythonAnywhere Web Tab.\nError: {e}")
        return

    # 2. قياس موارد الجهاز
    total, used, free = shutil.disk_usage("C:\\")
    free_gb = free // (2**30)
    disk_pct = round((used / total) * 100, 1)

    mem = MEMORYSTATUSEX()
    mem.dwLength = ctypes.sizeof(MEMORYSTATUSEX)
    ctypes.windll.kernel32.GlobalMemoryStatusEx(ctypes.byref(mem))
    ram_pct = mem.dwMemoryLoad

    status = f"Cloud: {ms}ms | RAM: {ram_pct}% | Disk: {disk_pct}% ({free_gb}GB free)"
    if free_gb < 15 or ram_pct > 90:
        log_activity(f"Critical Alert - {status}", "System Watchdog")
        notify_windows("Nexus Omni Resource Warning", status)
    else:
        log_activity(status, "System Watchdog")

if __name__ == "__main__":
    check_all()
