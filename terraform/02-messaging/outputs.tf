output "primary_topics" {
  description = "Primary topic names, in bus order."
  value       = [for name in local.topic_order : google_pubsub_topic.primary[name].name]
}

output "dead_letter_topics" {
  description = "Dead-letter topic for each primary topic."
  value       = { for name, topic in google_pubsub_topic.dead_letter : name => topic.name }
}

output "primary_subscriptions" {
  description = "Pull subscription for each primary topic."
  value       = { for name, subscription in google_pubsub_subscription.primary : name => subscription.name }
}

output "ordered_topics" {
  description = "Topics whose pull subscriptions require an ordering key."
  value       = [for name in local.topic_order : name if local.topics[name].ordering]
}
