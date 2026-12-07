output "stream_id" {
  value = oci_streaming_stream.orders.id
}

output "test_surface" {
  value = {
    partitions      = oci_streaming_stream.orders.partitions
    retention       = oci_streaming_stream.orders.retention_in_hours
    auto_create     = one([for k in oci_streaming_stream_pool.pipeline.kafka_settings : k.auto_create_topics_enable])
    pool_is_private = length(oci_streaming_stream_pool.pipeline.private_endpoint_settings) > 0
  }
}
