"""Read-only analysis of a captured Redis INFO snapshot; standard library only."""

from __future__ import annotations

import argparse
import json
from pathlib import Path

# Only recognized numeric metrics are retained. Never emit arbitrary INFO fields.
METRICS = {
    "used_memory", "maxmemory", "connected_clients", "maxclients",
    "evicted_keys", "rejected_connections", "blocked_clients",
    "rdb_last_bgsave_status", "aof_last_write_status",
}
STATUS_METRICS = {"rdb_last_bgsave_status", "aof_last_write_status"}


def parse_info(snapshot: str) -> dict[str, int | str]:
    """Parse selected fields from redis-cli INFO output, ignoring invalid lines."""
    metrics: dict[str, int | str] = {}
    for line in snapshot.splitlines():
        if not line or line.startswith("#") or ":" not in line:
            continue
        key, value = (part.strip() for part in line.split(":", 1))
        if key not in METRICS:
            continue
        if key in STATUS_METRICS:
            if value in {"ok", "err"}:
                metrics[key] = value
        else:
            try:
                number = int(value)
                if number >= 0:
                    metrics[key] = number
            except ValueError:
                continue
    return metrics


def analyze(snapshot: str) -> dict:
    """Return transparent diagnostic indicators, not automatic remediation."""
    m = parse_info(snapshot)
    findings = []

    def finding(level: str, code: str, message: str) -> None:
        findings.append({"level": level, "code": code, "message": message})

    for used, limit, label in (
        ("used_memory", "maxmemory", "memory"),
        ("connected_clients", "maxclients", "clients"),
    ):
        if used in m and limit in m and m[limit] > 0:
            ratio = m[used] / m[limit]
            if ratio >= 0.9:
                finding("warning", f"{label}_pressure",
                        f"{label.capitalize()} at {ratio:.0%} of configured limit; "
                        "investigate capacity and recent trends.")
        elif used in m and limit in m and m[limit] == 0:
            finding("info", f"{label}_limit_unknown",
                    f"No positive {label} limit reported; utilization cannot be calculated.")

    for key, code, message in (
        ("evicted_keys", "evictions", "Evictions have occurred; check change over time."),
        ("rejected_connections", "rejections",
         "Connections have been rejected; check change over time."),
        ("blocked_clients", "blocked_clients", "Blocked clients reported; review workload."),
    ):
        if m.get(key, 0) > 0:
            finding("info", code, message)

    for key in STATUS_METRICS:
        if m.get(key) == "err":
            finding("warning", key, "Redis reports a persistence operation error; inspect logs.")

    if not m:
        finding("info", "insufficient_data", "No supported INFO metrics were found.")

    return {
        "metrics": m,
        "findings": sorted(findings, key=lambda f: (f["level"] != "warning", f["code"])),
        "limitations": [
            "Single-snapshot heuristics are not an incident diagnosis.",
            "Counters are cumulative and may reset on restart; compare time series.",
            "No connection to Redis or other services is made.",
        ],
    }


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("snapshot", type=Path, help="Local text file containing Redis INFO output")
    args = parser.parse_args()
    try:
        snapshot = args.snapshot.read_text(encoding="utf-8")
    except (OSError, UnicodeError):
        parser.error("Could not read the snapshot as UTF-8 text.")
    print(json.dumps(analyze(snapshot), indent=2, sort_keys=True))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
