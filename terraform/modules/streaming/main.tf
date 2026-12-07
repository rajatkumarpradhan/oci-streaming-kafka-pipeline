resource "oci_streaming_stream_pool" "pipeline" {
  compartment_id = var.compartment_ocid
  name           = "pipeline-pool"

  kafka_settings {
    auto_create_topics_enable = false
    log_retention_hours       = 24
    num_partitions            = 1
  }

  private_endpoint_settings {
    subnet_id = var.subnet_id
  }

  freeform_tags = {
    project = "oci-streaming-kafka-pipeline"
  }
}

resource "oci_streaming_stream" "orders" {
  name               = "orders"
  partitions         = 2
  retention_in_hours = 24
  stream_pool_id     = oci_streaming_stream_pool.pipeline.id

  freeform_tags = {
    project = "oci-streaming-kafka-pipeline"
  }
}
