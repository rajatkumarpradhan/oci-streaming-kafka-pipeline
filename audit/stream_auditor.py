"""Kafka-style stream configuration auditor (dependency-free).

Checks a stream configuration document (JSON) against pipeline guardrails:
small partition count for dev, bounded retention, auto topic creation off,
private stream pool endpoint, and no plaintext credentials. Runs offline;
input shape:

  {"stream": {"name": "orders", "partitions": 2, "retention_hours": 24},
   "pool": {"private_endpoint": true, "auto_create_topics": false},
   "auth": {"mechanism": "SASL_SSL", "username": "tenancy/ns/user",
            "password": "auth-token"}}

NOTE: this tool does not call OCI. The bundled sample is simulated,
hand-written data, clearly labeled.
"""

import json
import re
import sys

VALID_MECHANISM = ("SASL_SSL", "RESOURCE_PRINCIPAL", "NONE")
MIN_RETENTION = 24
MAX_RETENTION = 168
MAX_PARTITIONS_DEV = 3


def validate_stream(stream):
    """Return problems with the stream block."""
    if not isinstance(stream, dict):
        return ["stream must be a JSON object"]
    problems = []
    if not isinstance(stream.get("name"), str) or not stream["name"].strip():
        problems.append("stream must have a name")
    parts = stream.get("partitions")
    if isinstance(parts, bool) or not isinstance(parts, int) or parts < 1:
        problems.append("partitions must be a positive integer")
    elif parts > MAX_PARTITIONS_DEV:
        problems.append("dev guardrail: partitions must be %d or fewer" % MAX_PARTITIONS_DEV)
    ret = stream.get("retention_hours")
    if isinstance(ret, bool) or not isinstance(ret, (int, float)):
        problems.append("retention_hours must be a number")
    elif ret < MIN_RETENTION or ret > MAX_RETENTION:
        problems.append("retention_hours must be %d-%d" % (MIN_RETENTION, MAX_RETENTION))
    return problems


def validate_pool(pool):
    """Return problems with the pool block."""
    if not isinstance(pool, dict):
        return ["pool must be a JSON object"]
    problems = []
    if pool.get("private_endpoint") is not True:
        problems.append("stream pool must use a private endpoint")
    if pool.get("auto_create_topics") is not False:
        problems.append("auto topic creation must be disabled")
    return problems


def validate_auth(auth):
    """Return problems with the auth block."""
    if not isinstance(auth, dict):
        return ["auth must be a JSON object"]
    problems = []
    mech = auth.get("mechanism")
    if mech not in VALID_MECHANISM:
        problems.append("mechanism must be one of %s" % (VALID_MECHANISM,))
    password = auth.get("password")
    if isinstance(password, str) and password:
        problems.append("password must not be stored in the config; use Vault")
    username = auth.get("username")
    if mech == "SASL_SSL":
        if not isinstance(username, str) or not re.match(r"^[^/]+/[^/]+/[^/]+$", username):
            problems.append("SASL_SSL username must look like tenancy/namespace/user")
    return problems


def audit_config(cfg):
    """Audit a parsed config document and return a list of findings."""
    findings = []
    findings.extend(validate_stream(cfg.get("stream", {})))
    findings.extend(validate_pool(cfg.get("pool", {})))
    findings.extend(validate_auth(cfg.get("auth", {})))
    return findings


def handle(raw):
    """Entry point: raw JSON config -> result dict."""
    try:
        cfg = json.loads(raw)
    except (TypeError, ValueError):
        return {"ok": False, "error": "invalid JSON"}
    if not isinstance(cfg, dict):
        return {"ok": False, "error": "config must be a JSON object"}
    findings = audit_config(cfg)
    return {
        "ok": True,
        "verdict": "pass" if not findings else "fail",
        "findings": findings,
    }


if __name__ == "__main__":
    data = sys.stdin.read()
    print(json.dumps(handle(data), indent=2, sort_keys=True))
