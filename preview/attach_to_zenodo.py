#!/usr/bin/env python3
"""Rebuild the preview PDF and attach it to the latest Zenodo version.

Run after a GitHub release has appeared on Zenodo (needs typst):
    ZENODO_TOKEN=... python3 preview/attach_to_zenodo.py
Token scopes: deposit:write and deposit:actions.
Zenodo allows file changes for 30 days after a version is published.
"""
import json
import os
import subprocess
import urllib.error
import urllib.request
from pathlib import Path

API = "https://zenodo.org/api/records"
CONCEPT_ID = "25656891"
PDF = "original-douay-rheims-preview.pdf"
ROOT = Path(__file__).resolve().parent.parent


def call(method, url, body=None, content_type="application/json"):
    if body is not None and not isinstance(body, bytes):
        body = json.dumps(body).encode()
    headers = {
        "Accept": "application/vnd.inveniordm.v1+json",
        "Authorization": "Bearer " + os.environ["ZENODO_TOKEN"],
        "User-Agent": "zenodo-preview-script",
    }
    if body is not None:
        headers["Content-Type"] = content_type
    request = urllib.request.Request(url, data=body, method=method, headers=headers)
    try:
        with urllib.request.urlopen(request, timeout=300) as response:
            data = response.read()
    except urllib.error.HTTPError as error:
        raise SystemExit(f"{method} {url}: {error.code} {error.read().decode()[:500]}")
    return json.loads(data) if data else None


def open_draft():
    record_id = call("GET", f"{API}/{CONCEPT_ID}/versions/latest")["id"]
    draft = f"{API}/{record_id}/draft"
    call("POST", draft)
    call("POST", f"{API}/{record_id}/file-modification", {})
    return record_id, draft


def attach(draft):
    if any(f["key"] == PDF for f in call("GET", f"{draft}/files")["entries"]):
        call("DELETE", f"{draft}/files/{PDF}")
    call("POST", f"{draft}/files", [{"key": PDF}])
    call("PUT", f"{draft}/files/{PDF}/content", (ROOT / PDF).read_bytes(), "application/octet-stream")
    call("POST", f"{draft}/files/{PDF}/commit")


def publish(draft, **metadata):
    record = call("GET", draft)
    body = {key: record[key] for key in ("access", "metadata", "custom_fields") if key in record}
    body["metadata"].update({"publisher": "Zenodo", **metadata})
    body["files"] = {"enabled": True, "default_preview": PDF}
    result = call("PUT", draft, body)
    if result.get("errors"):
        raise SystemExit(f"Draft not published: {result['errors']}")
    call("POST", f"{draft}/actions/publish")


if __name__ == "__main__":
    subprocess.run(["typst", "compile", "--root", ".", "preview/preview.typ", PDF], cwd=ROOT, check=True)
    record_id, draft = open_draft()
    attach(draft)
    publish(draft)
    print(f"https://zenodo.org/records/{record_id}")
