resource "google_service_account" "falco" {
  account_id   = "${var.name_prefix}-falco"
  display_name = "Falco runtime sensor"
  description  = "Publishes Falco alerts to raw-security-events. No project read roles."

  depends_on = [google_project_service.required]
}

resource "google_service_account" "trivy" {
  account_id   = "${var.name_prefix}-trivy"
  display_name = "Trivy vulnerability scanner"
  description  = "Publishes Trivy reports to raw-security-events. No project read roles."

  depends_on = [google_project_service.required]
}

resource "google_service_account" "prowler" {
  account_id   = "${var.name_prefix}-prowler"
  display_name = "Prowler CSPM scanner"
  description  = "Read-only project inventory. Publishes Prowler findings to raw-security-events."

  depends_on = [google_project_service.required]
}

resource "google_service_account_iam_member" "falco_workload_identity" {
  service_account_id = google_service_account.falco.name
  role               = "roles/iam.workloadIdentityUser"
  member             = "serviceAccount:${local.workload_pool}[${var.falco_namespace}/${var.falco_kubernetes_service_account}]"
}

resource "google_service_account_iam_member" "trivy_workload_identity" {
  service_account_id = google_service_account.trivy.name
  role               = "roles/iam.workloadIdentityUser"
  member             = "serviceAccount:${local.workload_pool}[${var.scanner_namespace}/${var.trivy_kubernetes_service_account}]"
}

resource "google_service_account_iam_member" "prowler_workload_identity" {
  service_account_id = google_service_account.prowler.name
  role               = "roles/iam.workloadIdentityUser"
  member             = "serviceAccount:${local.workload_pool}[${var.scanner_namespace}/${var.prowler_kubernetes_service_account}]"
}
