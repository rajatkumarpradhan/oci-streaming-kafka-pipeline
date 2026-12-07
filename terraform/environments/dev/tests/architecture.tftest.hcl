mock_provider "oci" {}

variables {
  region           = "ap-mumbai-1"
  tenancy_ocid     = "ocid1.tenancy.oc1..tftest"
  compartment_ocid = "ocid1.compartment.oc1..tftest"
  alarm_email      = "tftest@example.com"
}

run "small_partitions" {
  command = plan
  assert {
    condition     = tonumber(module.streaming.test_surface.partitions) <= 3
    error_message = "dev streams must stay at 3 or fewer partitions"
  }
}

run "retention_bounded" {
  command = plan
  assert {
    condition     = tonumber(module.streaming.test_surface.retention) >= 24 && tonumber(module.streaming.test_surface.retention) <= 168
    error_message = "retention must stay within 24-168 hours"
  }
}

run "no_auto_topics" {
  command = plan
  assert {
    condition     = module.streaming.test_surface.auto_create == false
    error_message = "auto topic creation must be disabled"
  }
}

run "pool_is_private" {
  command = plan
  assert {
    condition     = module.streaming.test_surface.pool_is_private && module.network.test_surface.private_subnet
    error_message = "stream pool must sit in a private endpoint on a private subnet"
  }
}

run "iam_scoped" {
  command = plan
  assert {
    condition     = tonumber(module.iam.test_surface.statements) == 3 && module.iam.test_surface.scoped && module.iam.test_surface.match_dg
    error_message = "IAM policy must hold three statements scoped to the worker dynamic group"
  }
}

run "alarm_wired" {
  command = apply
  assert {
    condition     = module.monitoring.test_surface.severity == "CRITICAL" && module.monitoring.test_surface.namespace == "oci_streaming" && module.monitoring.test_surface.enabled
    error_message = "alarm must be CRITICAL on oci_streaming and enabled"
  }
  assert {
    condition     = module.monitoring.test_surface.dest_is_topic
    error_message = "alarm destination must be the ONS topic"
  }
}
