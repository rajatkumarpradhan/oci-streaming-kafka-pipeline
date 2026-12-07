resource "oci_ons_notification_topic" "alerts" {
  compartment_id = var.compartment_ocid
  name           = "streaming-pipeline-alerts"
}

resource "oci_ons_subscription" "email" {
  compartment_id = var.compartment_ocid
  topic_id       = oci_ons_notification_topic.alerts.id
  protocol       = "EMAIL"
  endpoint       = var.alarm_email
}

resource "oci_monitoring_alarm" "stream_lag" {
  compartment_id        = var.compartment_ocid
  display_name          = "stream-consumer-lag-high"
  destinations          = [oci_ons_notification_topic.alerts.id]
  is_enabled            = true
  metric_compartment_id = var.compartment_ocid
  namespace             = "oci_streaming"
  query                 = "UncommittedMessagesCount[5m]{resourceId = \"${var.stream_id}\"}.groupingFunction().max() > 1000000"
  severity              = "CRITICAL"
  message_format        = "ONS_OPTIMIZED"

  freeform_tags = {
    project = "oci-streaming-kafka-pipeline"
  }
}
