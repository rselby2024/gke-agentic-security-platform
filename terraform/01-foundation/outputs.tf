output "network_name" {
  description = "Foundation VPC name."
  value       = google_compute_network.main.name
}

output "subnet_name" {
  description = "Node subnet name."
  value       = google_compute_subnetwork.nodes.name
}

output "cluster_name" {
  description = "Autopilot cluster name."
  value       = google_container_cluster.primary.name
}

output "cluster_location" {
  description = "Region of the Autopilot cluster."
  value       = google_container_cluster.primary.location
}

output "cluster_private_endpoint" {
  description = "Private control-plane endpoint. It is reachable from the node subnet and the pod range."
  value       = google_container_cluster.primary.private_cluster_config[0].private_endpoint
}

output "workload_identity_pool" {
  description = "Workload Identity pool for Kubernetes service accounts."
  value       = google_container_cluster.primary.workload_identity_config[0].workload_pool
}
