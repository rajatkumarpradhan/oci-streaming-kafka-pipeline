# oci-streaming-kafka-pipeline

A Kafka-compatible event pipeline on **OCI Streaming**: a stream pool with a
private endpoint and auto topic creation off, an `orders` stream with bounded
retention, least-privilege IAM for worker instances (stream-pull / stream-push
/ read stream-pools), and a Monitoring CRITICAL alarm on consumer lag. Plus a
dependency-free Python auditor that checks a stream configuration JSON against
pipeline guardrails.

## Deployment status (read this first)

Nothing in this repo has been applied to a live OCI tenancy. What has actually
run, in CI and locally:

- 20 Python unit + hygiene tests (`python -m unittest discover -s tests`)
- `terraform fmt -check -recursive`, `init -backend=false`, `validate`
- 6 offline `terraform test` runs against a mocked provider (no cloud calls)

The Python auditor runs offline against JSON documents. The bundled
`audit/sample_stream_config.json` is a SIMULATED, hand-written sample, clearly
labeled as such. Real deployment waits on tenancy credentials and explicit
approval; see the bottom of this README.

## Architecture

```
producers (instance principals) --> OCI Streaming "orders" stream
                                          |  stream pool, private endpoint
                                          |  2 partitions, 24 h retention
consumers (instance principals) <---------+
                                          |
        Monitoring alarm (uncommitted messages high) -> ONS topic -> email
```

| Module | Resources |
|---|---|
| `network` | VCN + private subnet (no internet ingress) |
| `streaming` | stream pool (Kafka settings, private endpoint) + orders stream |
| `iam` | dynamic group (instance principals) + 3-statement scoped policy |
| `monitoring` | ONS topic + CRITICAL alarm on uncommitted messages |

## Python tool: stream auditor

`audit/stream_auditor.py` validates a stream config document: small partition
count for dev, retention within 24-168 hours, auto topic creation off, private
pool endpoint, and no plaintext credentials. Pure standard library, no OCI SDK.

```sh
python audit/stream_auditor.py < audit/sample_stream_config.json
```

## CI

GitHub Actions (`.github/workflows/ci.yml`) runs the Python test matrix
(3.10-3.12) and the Terraform gates above. Everything runs with no cloud
credentials.

## Real deployment path (not done yet)

1. Fill `terraform/environments/dev/terraform.tfvars` from `.example` (never commit it).
2. `terraform -chdir=terraform/environments/dev init && apply` with your own tenancy.
3. Produce and consume a test message with the Kafka API against the pool endpoint.
4. Only after a verified `apply` may anyone claim this is deployed. No Oracle
   confidential code or customer data is used anywhere in this repo.
