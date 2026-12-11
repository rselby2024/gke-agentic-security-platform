variable "project_id" {
  description = "GCP project that hosts the event bus. Billing must already be enabled."
  type        = string
}

variable "region" {
  description = "Region where Pub/Sub stores messages. Match the foundation cluster region."
  type        = string
  default     = "us-central1"
}

variable "ack_deadline_seconds" {
  description = "Time a worker has to acknowledge a message before Pub/Sub redelivers it."
  type        = number
  default     = 60
}

variable "max_delivery_attempts" {
  description = "Deliveries to attempt before Pub/Sub moves a message to its dead-letter topic. The minimum is 5."
  type        = number
  default     = 5

  validation {
    condition     = var.max_delivery_attempts >= 5 && var.max_delivery_attempts <= 100
    error_message = "max_delivery_attempts must be from 5 to 100."
  }
}

variable "primary_message_retention" {
  description = "How long a primary topic keeps a message. 604800s is 7 days."
  type        = string
  default     = "604800s"
}

variable "dead_letter_message_retention" {
  description = "How long a dead-letter topic keeps a message. 1209600s is 14 days."
  type        = string
  default     = "1209600s"
}
