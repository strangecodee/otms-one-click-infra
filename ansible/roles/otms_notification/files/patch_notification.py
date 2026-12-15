#!/usr/bin/env python3
"""Patch notification_api.py to fetch employee emails from Employee API."""
import sys
from pathlib import Path

target = Path(sys.argv[1])
text = target.read_text(encoding="utf-8")
marker = "# OTMS_EMPLOYEE_API_PATCH"
if marker in text:
    sys.exit(0)

old_fn = "def send_mail_to_all_users():"
patch = '''# OTMS_EMPLOYEE_API_PATCH
def send_mail_to_all_users():
    """Fetch employee emails from Employee API when configured (fallback to Elasticsearch)."""
    import json
    import urllib.request
    logger = get_logger()
    config_content = read_configuration()
    try:
        emp_url = config_content.getProperty("employee_api_url")
    except Exception:
        emp_url = None
    if emp_url:
        try:
            with urllib.request.urlopen(emp_url, timeout=10) as resp:
                employees = json.loads(resp.read().decode("utf-8")) or []
            for emp in employees:
                email_id = emp.get("email") or emp.get("email_id")
                if email_id and "@" in email_id:
                    send_mail(email_id)
            return
        except Exception as e:
            logger.error("Error fetching employees from %s: %s", emp_url, e)
            return
    _orig_send_mail_to_all_users()

def _orig_send_mail_to_all_users():'''

if old_fn not in text:
    raise SystemExit(f"Expected '{old_fn}' in {target}")

target.write_text(text.replace(old_fn, patch, 1), encoding="utf-8")
