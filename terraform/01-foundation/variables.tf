variable "project_id" {
  description = "GCP project that hosts the foundation. Billing must already be enabled."
  type        = string
}

variable "region" {
  description = "Region for the subnet, Cloud NAT, and the regional Autopilot cluster."
  type        = string
  default     = "us-central1"
}

variable "name_prefix" {
  description = "Prefix used for foundation resource names."
  type        = string
  default     = "agentic-security"
}

variable "subnet_cidr" {
  description = "Primary CIDR for nodes. Shown on the VPC diagram as 10.0.0.0/20."
  type        = string
  default     = "10.0.0.0/20"
}

variable "pod_cidr" {
  description = "Secondary CIDR for pods. Must not overlap the subnet, service, or control-plane ranges."
  type        = string
  default     = "10.4.0.0/14"
}

variable "service_cidr" {
  description = "Secondary CIDR for services. Must not overlap the subnet, pod, or control-plane ranges."
  type        = string
  default     = "10.8.0.0/20"
}

variable "master_ipv4_cidr_block" {
  description = "/28 CIDR for the private control plane. Must not overlap the subnet, pod, or service ranges."
  type        = string
  default     = "172.16.0.0/28"

  validation {
    condition     = can(cidrhost(var.master_ipv4_cidr_block, 0)) && split("/", var.master_ipv4_cidr_block)[1] == "28"
    error_message = "master_ipv4_cidr_block must be a /28 CIDR."
  }
}

variable "deletion_protection" {
  description = "When true, Terraform refuses to destroy the cluster. Set false in a reviewed change before destroy."
  type        = bool
  default     = true
}
