locals {
  labels = {
    platform   = "agentic-security"
    component  = "messaging"
    managed-by = "terraform"
  }

  required_services = toset([
    "pubsub.googleapis.com",
    "iam.googleapis.com",
  ])

  # Bus order. Ordering is limited to the approval and governance hops so
  # messages for one incident stay in sequence.
  topic_order = [
    "raw-security-events",
    "security-findings",
    "observed-findings",
    "analyzed-incidents",
    "approval-requests",
    "approval-decisions",
    "governance-decisions",
    "incident-reports",
  ]

  ordered_topics = toset([
    "approval-requests",
    "approval-decisions",
    "governance-decisions",
  ])

  topics = {
    for name in local.topic_order : name => {
      ordering = contains(local.ordered_topics, name)
    }
  }
}
