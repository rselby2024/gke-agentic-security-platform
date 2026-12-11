variable "project_id" {
  description = "GCP project that hosts the scanners and the raw-security-events topic."
  type        = string
}

variable "region" {
  description = "Region used by the provider. Pub/Sub and Cloud Logging sinks are not regional resources."
  type        = string
  default     = "us-central1"
}

variable "name_prefix" {
  description = "Prefix for security-source resource names. Match the foundation prefix."
  type        = string
  default     = "agentic-security"
}

variable "raw_security_events_topic" {
  description = "Primary topic created by terraform/02-messaging. This stack does not create it."
  type        = string
  default     = "raw-security-events"
}

variable "falco_namespace" {
  description = "Namespace of the Falco Kubernetes service account."
  type        = string
  default     = "falco"
}

variable "falco_kubernetes_service_account" {
  description = "Kubernetes service account name the Falco DaemonSet must use."
  type        = string
  default     = "falco"
}

variable "scanner_namespace" {
  description = "Namespace of the Trivy and Prowler Kubernetes service accounts."
  type        = string
  default     = "security"
}

variable "trivy_kubernetes_service_account" {
  description = "Kubernetes service account name the Trivy CronJob must use."
  type        = string
  default     = "trivy"
}

variable "prowler_kubernetes_service_account" {
  description = "Kubernetes service account name the Prowler CronJob must use."
  type        = string
  default     = "prowler"
}

variable "enable_scc_notifications" {
  description = "Export active Security Command Center findings to raw-security-events. Leave false until SCC is activated and the Terraform principal can manage project notification configs."
  type        = bool
  default     = false
}

variable "scc_location" {
  description = "Security Command Center location. Use global unless data residency is enabled."
  type        = string
  default     = "global"

  validation {
    condition     = contains(["global", "us", "eu", "sa"], var.scc_location)
    error_message = "scc_location must be one of global, us, eu, or sa."
  }
}

variable "scc_notification_filter" {
  description = "Findings filter used when Security Command Center export is enabled."
  type        = string
  default     = "state = \"ACTIVE\""
}
