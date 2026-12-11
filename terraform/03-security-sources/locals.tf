locals {
  workload_pool = "${var.project_id}.svc.id.goog"

  platform_namespaces = [
    "ai-agents",
    "ai-governance",
    "app01",
    "falco",
    "mcp",
    "mcp-gateway",
    "security",
    "shared-services",
  ]

  namespace_match = join(" OR ", [
    for namespace in local.platform_namespaces : "resource.labels.namespace_name=\"${namespace}\""
  ])

  logging_filter = <<-EOT
    log_id("cloudaudit.googleapis.com/activity")
    OR log_id("cloudaudit.googleapis.com/system_event")
    OR (
      resource.type="k8s_cluster"
      AND log_id("events")
      AND severity>=WARNING
    )
    OR (
      resource.type="k8s_container"
      AND severity>=WARNING
      AND (${local.namespace_match})
    )
  EOT

  prowler_roles = toset([
    "roles/viewer",
    "roles/iam.securityReviewer",
    "roles/serviceusage.serviceUsageConsumer",
    "roles/cloudasset.viewer",
  ])

  required_services = toset([
    "cloudasset.googleapis.com",
    "iam.googleapis.com",
    "logging.googleapis.com",
    "pubsub.googleapis.com",
    "serviceusage.googleapis.com",
  ])
}
