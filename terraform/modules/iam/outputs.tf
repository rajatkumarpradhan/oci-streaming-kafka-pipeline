output "test_surface" {
  value = {
    statements = length(oci_identity_policy.stream_workers.statements)
    scoped     = alltrue([for s in oci_identity_policy.stream_workers.statements : can(regex("in compartment id", s))])
    match_dg   = can(regex("dynamic-group stream-workers", oci_identity_policy.stream_workers.statements[0]))
  }
}
