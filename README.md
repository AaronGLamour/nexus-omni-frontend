# Nexus Omni - Autonomous Full-Stack Telemetry & Automation Ecosystem

**Nexus Omni** is a self-sustaining, full-stack activity telemetry, system health monitoring, and automated cloud backup ecosystem built with **Flutter (Web/PWA)**, **Python**, and **SQLIte**.

Designed to operate with zero recurring infrastructure costs, it bypasses free-tier cloud restrictions by orchestrating local Windows Task Scheduler agents alongside a secured cloud REST API.

---

## System Architecture

```text
Local Windows Machine (nexus_agent.py | cloud_backup.py | local_digest.py | nexus_client.py)
      |
      v (HTTPS + Bearer Token Auth)
Cloud Server (PythonAnywhere /api/v1/records + SQLIte + Flutter Web PWA)
```

---

## Key Features

* **Secured Cloud API & PWA Dashboard:** Hosted on PythonAnywhere with Bearer Token authentication (`NEXUS_API_KEY`) and installable as a standalone Desktop PWA.
* **Hybrid Uptime & Resource Watchdog (`nexus_agent.py`):** Runs hourly to measure cloud latency (ms), RAM load, and disk space with native Windows alerts.
* **Zero-Cost Automated Backups (`cloud_backup.py`):** Pulls, verifies, and rotates daily JSON snapshots locally with a 7-day retention policy.
* **Automated Daily Digest (`local_digest.py`):** Aggregates total stored logs and highlights the most active modules every evening.
* **Global Telemetry Module (`nexus_client.py`):** Installed globally in Python site-packages for two-line logging from any project.

---

## Repository Structure

| File | Role |
| :--- | :--- |
| `lib/main.dart` | Flutter Web / PWA dashboard UI and activity charts |
| `nexus_client.py` | Lightweight HTTP client wrapper for authenticated logging |
| `nexus_agent.py` | Hourly cloud latency & local hardware (RAM/Disk) watchdog |
| `cloud_backup.py` | Automated daily database backup with verification and rotation |
| `local_digest.py` | Scheduled daily analytics summary generator |

---

## Author

**Ashraf Rabie (Aaron Glamour)** - Software Engineering & Computer Science Student  
[GitHub](https://github.com/AaronGLamour) | [Backend Repository](https://github.com/AaronGLamour/nexus-omni-backend)
