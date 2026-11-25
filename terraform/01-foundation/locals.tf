locals {
  network_name = "${var.name_prefix}-vpc"
  subnet_name  = "${var.name_prefix}-subnet"
  cluster_name = var.name_prefix

  # private.googleapis.com. Current Google documentation assigns 199.36.153.8/30
  # to this VIP. restricted.googleapis.com is 199.36.153.4/30 and stays out of
  # this stack until VPC Service Controls is added.
  private_google_access_cidr = "199.36.153.8/30"
  private_google_access_ips = [
    "199.36.153.8",
    "199.36.153.9",
    "199.36.153.10",
    "199.36.153.11",
  ]

  # Direct connectivity that bypasses the Google Front Ends. Private Google
  # Access documentation requires an egress allow for this range alongside the VIP.
  google_api_direct_cidr = "34.126.0.0/18"

  labels = {
    platform   = "agentic-security"
    component  = "foundation"
    managed-by = "terraform"
  }

  required_services = toset([
    "compute.googleapis.com",
    "container.googleapis.com",
    "dns.googleapis.com",
    "iam.googleapis.com",
    "logging.googleapis.com",
    "monitoring.googleapis.com",
    "serviceusage.googleapis.com",
  ])
}
