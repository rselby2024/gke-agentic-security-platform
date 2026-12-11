resource "google_pubsub_topic" "primary" {
  for_each = local.topics

  name                       = each.key
  message_retention_duration = var.primary_message_retention

  message_storage_policy {
    allowed_persistence_regions = [var.region]
  }

  labels = merge(local.labels, {
    role = "primary"
  })

  depends_on = [google_project_service.required]
}

resource "google_pubsub_topic" "dead_letter" {
  for_each = local.topics

  name                       = "${each.key}-dead-letter"
  message_retention_duration = var.dead_letter_message_retention

  message_storage_policy {
    allowed_persistence_regions = [var.region]
  }

  labels = merge(local.labels, {
    role = "dead-letter"
  })

  depends_on = [google_project_service.required]
}
