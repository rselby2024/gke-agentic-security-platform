resource "google_pubsub_topic_iam_member" "falco_publisher" {
  project = var.project_id
  topic   = data.google_pubsub_topic.raw_security_events.name
  role    = "roles/pubsub.publisher"
  member  = "serviceAccount:${google_service_account.falco.email}"
}

resource "google_pubsub_topic_iam_member" "trivy_publisher" {
  project = var.project_id
  topic   = data.google_pubsub_topic.raw_security_events.name
  role    = "roles/pubsub.publisher"
  member  = "serviceAccount:${google_service_account.trivy.email}"
}

resource "google_pubsub_topic_iam_member" "prowler_publisher" {
  project = var.project_id
  topic   = data.google_pubsub_topic.raw_security_events.name
  role    = "roles/pubsub.publisher"
  member  = "serviceAccount:${google_service_account.prowler.email}"
}

resource "google_project_iam_member" "prowler" {
  for_each = local.prowler_roles

  project = var.project_id
  role    = each.value
  member  = "serviceAccount:${google_service_account.prowler.email}"
}

resource "google_project_iam_custom_role" "prowler_storage_iam_viewer" {
  role_id     = "prowlerStorageIamViewer"
  title       = "Prowler storage IAM viewer"
  description = "Lets Prowler read Cloud Storage bucket IAM policies. roles/viewer does not include this permission."
  permissions = ["storage.buckets.getIamPolicy"]
  stage       = "GA"

  depends_on = [google_project_service.required]
}

resource "google_project_iam_member" "prowler_storage_iam_viewer" {
  project = var.project_id
  role    = google_project_iam_custom_role.prowler_storage_iam_viewer.name
  member  = "serviceAccount:${google_service_account.prowler.email}"
}
