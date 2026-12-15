#!/usr/bin/env python3
"""Patch Attendance-api postgres_conn.py for autocommit, extras, and upsert on conflict."""
import sys
from pathlib import Path

target = Path(sys.argv[1])
text = target.read_text(encoding="utf-8")

if "import psycopg2.extras" not in text:
    text = text.replace("import psycopg2\n", "import psycopg2\nimport psycopg2.extras\n", 1)

if "self.client.autocommit = True" not in text:
    text = text.replace(
        "port=yaml_values['postgres']['port'])",
        "port=yaml_values['postgres']['port'])\n        self.client.autocommit = True",
        1,
    )

old_insert = 'insert_query = """INSERT INTO records (id, name, status, date) VALUES (%s,%s,%s,%s)"""'
new_insert = 'insert_query = """INSERT INTO records (id, name, status, date) VALUES (%s,%s,%s,%s) ON CONFLICT (id) DO UPDATE SET name = EXCLUDED.name, status = EXCLUDED.status, date = EXCLUDED.date"""'
if old_insert in text:
    text = text.replace(old_insert, new_insert, 1)

target.write_text(text, encoding="utf-8")
