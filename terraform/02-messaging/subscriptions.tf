resource "google_pubsub_subscription" "primary" {
  for_each = local.topics

  name                       = "${each.key}-pull"
  topic                      = google_pubsub_topic.primary[each.key].id
  ack_deadline_seconds       = var.ack_deadline_seconds
  message_retention_duration = var.primary_message_retention
  retain_acked_messages      = false
  enable_message_ordering    = each.value.ordering

  expiration_policy {
    ttl = ""
  }

  retry_policy {
    minimum_backoff = "10s"
    maximum_backoff = "600s"
  }

  dead_letter_policy {
    dead_letter_topic     = google_pubsub_topic.dead_letter[each.key].id
    max_delivery_attempts = var.max_delivery_attempts
  }

  labels = merge(local.labels, {
    role = "primary"
  })
}

resource "google_pubsub_subscription" "dead_letter" {
  for_each = local.topics

  name                       = "${each.key}-dead-letter-pull"
  topic                      = google_pubsub_topic.dead_letter[each.key].id
  ack_deadline_seconds       = var.ack_deadline_seconds
  message_retention_duration = var.dead_letter_message_retention
  retain_acked_messages      = false

  expiration_policy {
    ttl = ""
  }

  labels = merge(local.labels, {
    role = "dead-letter"
  })
}
