import json
import unittest

from audit import stream_auditor as auditor

GOOD = {
    "stream": {"name": "orders", "partitions": 2, "retention_hours": 24},
    "pool": {"private_endpoint": True, "auto_create_topics": False},
    "auth": {"mechanism": "RESOURCE_PRINCIPAL"},
}


def good():
    return json.loads(json.dumps(GOOD))


class TestHandle(unittest.TestCase):
    def test_invalid_json(self):
        self.assertEqual(auditor.handle("{nope")["error"], "invalid JSON")

    def test_non_object(self):
        self.assertEqual(auditor.handle("[1]")["error"], "config must be a JSON object")

    def test_good_passes(self):
        out = auditor.handle(json.dumps(GOOD))
        self.assertTrue(out["ok"])
        self.assertEqual(out["verdict"], "pass")
        self.assertEqual(out["findings"], [])


class TestStream(unittest.TestCase):
    def test_too_many_partitions(self):
        c = good()
        c["stream"]["partitions"] = 8
        self.assertTrue(any("partitions" in f for f in auditor.audit_config(c)))

    def test_retention_too_long(self):
        c = good()
        c["stream"]["retention_hours"] = 720
        self.assertTrue(any("retention_hours" in f for f in auditor.audit_config(c)))

    def test_retention_too_short(self):
        c = good()
        c["stream"]["retention_hours"] = 1
        self.assertTrue(any("retention_hours" in f for f in auditor.audit_config(c)))

    def test_missing_name(self):
        c = good()
        del c["stream"]["name"]
        self.assertTrue(any("name" in f for f in auditor.audit_config(c)))


class TestPool(unittest.TestCase):
    def test_public_pool(self):
        c = good()
        c["pool"]["private_endpoint"] = False
        self.assertTrue(any("private endpoint" in f for f in auditor.audit_config(c)))

    def test_auto_create_on(self):
        c = good()
        c["pool"]["auto_create_topics"] = True
        self.assertTrue(any("auto topic" in f for f in auditor.audit_config(c)))


class TestAuth(unittest.TestCase):
    def test_bad_mechanism(self):
        c = good()
        c["auth"] = {"mechanism": "PLAIN_TEXT"}
        self.assertTrue(any("mechanism" in f for f in auditor.audit_config(c)))

    def test_password_stored(self):
        c = good()
        c["auth"]["password"] = "s3cret"
        self.assertTrue(any("Vault" in f for f in auditor.audit_config(c)))

    def test_sasl_username_shape(self):
        c = good()
        c["auth"] = {"mechanism": "SASL_SSL", "username": "justauser"}
        self.assertTrue(any("tenancy/namespace/user" in f for f in auditor.audit_config(c)))


if __name__ == "__main__":
    unittest.main()
