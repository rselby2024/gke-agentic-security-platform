resource "google_compute_firewall" "egress_private_google_access" {
  name        = "${var.name_prefix}-egress-private-google-access"
  network     = google_compute_network.main.name
  description = "Allow HTTPS to the Private Google Access VIP 199.36.153.8/30."
  direction   = "EGRESS"
  priority    = 1000

  allow {
    protocol = "tcp"
    ports    = ["443"]
  }

  destination_ranges = [local.private_google_access_cidr]

  log_config {
    metadata = "INCLUDE_ALL_METADATA"
  }
}

resource "google_compute_firewall" "egress_google_api_direct" {
  name        = "${var.name_prefix}-egress-google-api-direct"
  network     = google_compute_network.main.name
  description = "Allow HTTPS to 34.126.0.0/18 for Google APIs that connect directly, bypassing the front ends."
  direction   = "EGRESS"
  priority    = 1000

  allow {
    protocol = "tcp"
    ports    = ["443"]
  }

  destination_ranges = [local.google_api_direct_cidr]

  log_config {
    metadata = "INCLUDE_ALL_METADATA"
  }
}

resource "google_compute_firewall" "egress_control_plane" {
  name        = "${var.name_prefix}-egress-control-plane"
  network     = google_compute_network.main.name
  description = "Allow nodes to reach the private GKE control plane."
  direction   = "EGRESS"
  priority    = 1000

  allow {
    protocol = "tcp"
    ports    = ["443"]
  }

  destination_ranges = [var.master_ipv4_cidr_block]

  log_config {
    metadata = "INCLUDE_ALL_METADATA"
  }
}

resource "google_compute_firewall" "egress_deny_all" {
  name        = "${var.name_prefix}-egress-deny-all"
  network     = google_compute_network.main.name
  description = "Deny remaining egress. Higher-priority allows and GKE-managed rules still match first."
  direction   = "EGRESS"
  priority    = 65534

  deny {
    protocol = "all"
  }

  destination_ranges = ["0.0.0.0/0"]

  log_config {
    metadata = "INCLUDE_ALL_METADATA"
  }
}

resource "google_compute_firewall" "ingress_deny_all" {
  name        = "${var.name_prefix}-ingress-deny-all"
  network     = google_compute_network.main.name
  description = "Deny remaining ingress. GKE-managed rules for the control plane and nodes match first."
  direction   = "INGRESS"
  priority    = 65534

  deny {
    protocol = "all"
  }

  source_ranges = ["0.0.0.0/0"]

  log_config {
    metadata = "INCLUDE_ALL_METADATA"
  }
}
