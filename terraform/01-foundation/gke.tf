resource "google_container_cluster" "primary" {
  name     = local.cluster_name
  location = var.region

  enable_autopilot = true
  networking_mode  = "VPC_NATIVE"

  # Autopilot always runs Dataplane V2. Set the provider so the Google
  # provider does not send its Standard-cluster default of LEGACY_DATAPATH.
  datapath_provider = "ADVANCED_DATAPATH"

  network    = google_compute_network.main.id
  subnetwork = google_compute_subnetwork.nodes.id

  release_channel {
    channel = "REGULAR"
  }

  ip_allocation_policy {
    cluster_secondary_range_name  = "pods"
    services_secondary_range_name = "services"
  }

  private_cluster_config {
    enable_private_nodes    = true
    enable_private_endpoint = true
    master_ipv4_cidr_block  = var.master_ipv4_cidr_block

    master_global_access_config {
      enabled = false
    }
  }

  master_authorized_networks_config {
    gcp_public_cidrs_access_enabled      = false
    private_endpoint_enforcement_enabled = true

    cidr_blocks {
      cidr_block   = var.subnet_cidr
      display_name = "node-subnet"
    }

    cidr_blocks {
      cidr_block   = var.pod_cidr
      display_name = "pods"
    }
  }

  workload_identity_config {
    workload_pool = "${var.project_id}.svc.id.goog"
  }

  dns_config {
    cluster_dns       = "CLOUD_DNS"
    cluster_dns_scope = "CLUSTER_SCOPE"
  }

  resource_labels     = local.labels
  deletion_protection = var.deletion_protection

  timeouts {
    create = "45m"
    update = "45m"
    delete = "45m"
  }

  depends_on = [
    google_project_service.required,
    google_compute_router_nat.nat,
    google_dns_record_set.googleapis_wildcard,
    google_dns_record_set.gcr_wildcard,
    google_dns_record_set.pkg_dev_wildcard,
    google_compute_firewall.egress_private_google_access,
    google_compute_firewall.egress_control_plane,
  ]
}
