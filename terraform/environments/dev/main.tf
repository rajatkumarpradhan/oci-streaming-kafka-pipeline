module "network" {
  source           = "../../modules/network"
  compartment_ocid = var.compartment_ocid
}

module "streaming" {
  source           = "../../modules/streaming"
  compartment_ocid = var.compartment_ocid
  subnet_id        = module.network.subnet_id
}

module "iam" {
  source           = "../../modules/iam"
  compartment_ocid = var.compartment_ocid
  tenancy_ocid     = var.tenancy_ocid
}

module "monitoring" {
  source           = "../../modules/monitoring"
  compartment_ocid = var.compartment_ocid
  alarm_email      = var.alarm_email
  stream_id        = module.streaming.stream_id
}
