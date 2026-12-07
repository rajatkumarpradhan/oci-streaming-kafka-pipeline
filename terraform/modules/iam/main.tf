resource "oci_identity_dynamic_group" "stream_workers" {
  compartment_id = var.tenancy_ocid
  name           = "stream-workers"
  description    = "Compute instances allowed to use the streaming pipeline"
  matching_rule  = "instance.compartment.id = '${var.compartment_ocid}'"
}

resource "oci_identity_policy" "stream_workers" {
  compartment_id = var.tenancy_ocid
  name           = "stream-workers-policy"
  description    = "Least-privilege streaming access for worker instances"
  statements = [
    "allow dynamic-group stream-workers to use stream-pull in compartment id ${var.compartment_ocid}",
    "allow dynamic-group stream-workers to use stream-push in compartment id ${var.compartment_ocid}",
    "allow dynamic-group stream-workers to read stream-pools in compartment id ${var.compartment_ocid}",
  ]
}
