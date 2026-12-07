resource "oci_core_vcn" "pipeline" {
  compartment_id = var.compartment_ocid
  cidr_blocks    = ["10.44.0.0/16"]
  display_name   = "streaming-vcn"
  dns_label      = "streaming"
}

resource "oci_core_subnet" "private" {
  compartment_id             = var.compartment_ocid
  vcn_id                     = oci_core_vcn.pipeline.id
  cidr_block                 = "10.44.1.0/24"
  display_name               = "streaming-private"
  dns_label                  = "private"
  prohibit_internet_ingress  = true
  prohibit_public_ip_on_vnic = true
}
