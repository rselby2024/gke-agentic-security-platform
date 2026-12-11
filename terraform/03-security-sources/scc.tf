resource "google_scc_v2_project_notification_config" "raw_security_events" {
  count = var.enable_scc_notifications ? 1 : 0

  config_id    = "${var.name_prefix}-raw-security-events"
  project      = var.project_id
  location     = var.scc_location
  description  = "Active Security Command Center findings for the security platform."
  pubsub_topic = data.google_pubsub_topic.raw_security_events.id

  streaming_config {
    filter = var.scc_notification_filter
  }

  depends_on = [google_project_service.security_center]
}

resource "google_pubsub_topic_iam_member" "scc_publisher" {
  count = var.enable_scc_notifications ? 1 : 0

  project = var.project_id
  topic   = data.google_pubsub_topic.raw_security_events.name
  role    = "roles/pubsub.publisher"
  member  = "serviceAccount:${google_scc_v2_project_notification_config.raw_security_events[0].service_account}"
}
