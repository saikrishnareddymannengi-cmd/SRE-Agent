"""Offline diagnostics regression tests; no service credentials or dependencies."""

import unittest
from scripts.redis_snapshot_triage import analyze, parse_info


class SnapshotTriageTests(unittest.TestCase):
    def test_memory_pressure(self):
        result = analyze("used_memory:95\nmaxmemory:100\n")
        self.assertEqual(result["findings"][0]["code"], "memory_pressure")
        self.assertEqual(result["findings"][0]["level"], "warning")

    def test_client_pressure(self):
        result = analyze("connected_clients:90\nmaxclients:100\n")
        self.assertEqual(result["findings"][0]["code"], "clients_pressure")

    def test_unlimited_memory(self):
        result = analyze("used_memory:42\nmaxmemory:0\n")
        self.assertEqual(result["findings"][0]["code"], "memory_limit_unknown")

    def test_counters_are_informational(self):
        result = analyze("evicted_keys:1\nrejected_connections:1\n")
        self.assertEqual({f["level"] for f in result["findings"]}, {"info"})

    def test_persistence_error(self):
        result = analyze("rdb_last_bgsave_status:err\naof_last_write_status:ok\n")
        self.assertEqual([f["code"] for f in result["findings"]],
                         ["rdb_last_bgsave_status"])

    def test_ignores_unknown_fields_and_malformed_metrics(self):
        result = parse_info("# Server\nrun_id:private\nport:6379\nused_memory:bad\n"
                            "maxmemory:-1\nblocked_clients:2\r\n")
        self.assertEqual(result, {"blocked_clients": 2})

    def test_empty_snapshot(self):
        self.assertEqual(analyze("")["findings"][0]["code"], "insufficient_data")

    def test_healthy_snapshot(self):
        self.assertEqual(analyze("used_memory:10\nmaxmemory:100\n")["findings"], [])


if __name__ == "__main__":
    unittest.main()
