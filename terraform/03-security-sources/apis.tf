resource "google_project_service" "required" {
  for_each = local.required_services

  project            = var.project_id
  service            = each.value
  disable_on_destroy = false
}

resource "google_project_service" "security_center" {
  count = var.enable_scc_notifications ? 1 : 0

  project            = var.project_id
  service            = "securitycenter.googleapis.com"
  disable_on_destroy = false
}

data "google_pubsub_topic" "raw_security_events" {
  project = var.project_id
  name    = var.raw_security_events_topic

  depends_on = [google_project_service.required]
}
