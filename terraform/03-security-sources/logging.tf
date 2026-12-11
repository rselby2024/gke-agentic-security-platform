resource "google_logging_project_sink" "raw_security_events" {
  name                   = "${var.name_prefix}-raw-security-events"
  destination            = "pubsub.googleapis.com/${data.google_pubsub_topic.raw_security_events.id}"
  filter                 = local.logging_filter
  unique_writer_identity = true
  description            = "Admin Activity, System Event, and warning-or-higher platform workload logs."

  depends_on = [google_project_service.required]
}

resource "google_pubsub_topic_iam_member" "logging_sink_publisher" {
  project = var.project_id
  topic   = data.google_pubsub_topic.raw_security_events.name
  role    = "roles/pubsub.publisher"
  member  = google_logging_project_sink.raw_security_events.writer_identity
}
