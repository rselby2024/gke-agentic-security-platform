output "falco_service_account" {
  description = "Falco Google service account email."
  value       = google_service_account.falco.email
}

output "trivy_service_account" {
  description = "Trivy Google service account email."
  value       = google_service_account.trivy.email
}

output "prowler_service_account" {
  description = "Prowler Google service account email."
  value       = google_service_account.prowler.email
}

output "workload_identity_bindings" {
  description = "Kubernetes service accounts that are allowed to mint the scanner identities."
  value = {
    falco   = "${var.falco_namespace}/${var.falco_kubernetes_service_account}"
    trivy   = "${var.scanner_namespace}/${var.trivy_kubernetes_service_account}"
    prowler = "${var.scanner_namespace}/${var.prowler_kubernetes_service_account}"
  }
}

output "logging_sink" {
  description = "Cloud Logging sink that publishes to raw-security-events."
  value       = google_logging_project_sink.raw_security_events.name
}

output "scc_notifications_enabled" {
  description = "Whether Security Command Center findings are exported."
  value       = var.enable_scc_notifications
}
