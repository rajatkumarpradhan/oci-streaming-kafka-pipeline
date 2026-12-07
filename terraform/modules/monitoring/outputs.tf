output "topic_id" {
  value = oci_ons_notification_topic.alerts.id
}

output "test_surface" {
  value = {
    severity      = oci_monitoring_alarm.stream_lag.severity
    namespace     = oci_monitoring_alarm.stream_lag.namespace
    enabled       = oci_monitoring_alarm.stream_lag.is_enabled
    dest_is_topic = oci_monitoring_alarm.stream_lag.destinations[0] == oci_ons_notification_topic.alerts.id
  }
}
