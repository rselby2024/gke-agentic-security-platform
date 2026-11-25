resource "google_dns_managed_zone" "googleapis" {
  name        = "${var.name_prefix}-googleapis"
  dns_name    = "googleapis.com."
  description = "Resolve Google APIs to the Private Google Access VIP."
  visibility  = "private"

  private_visibility_config {
    networks {
      network_url = google_compute_network.main.id
    }
  }

  depends_on = [google_project_service.required]
}

resource "google_dns_record_set" "private_googleapis" {
  name         = "private.googleapis.com."
  managed_zone = google_dns_managed_zone.googleapis.name
  type         = "A"
  ttl          = 300
  rrdatas      = local.private_google_access_ips
}

resource "google_dns_record_set" "googleapis_wildcard" {
  name         = "*.googleapis.com."
  managed_zone = google_dns_managed_zone.googleapis.name
  type         = "CNAME"
  ttl          = 300
  rrdatas      = ["private.googleapis.com."]
}

resource "google_dns_managed_zone" "gcr" {
  name        = "${var.name_prefix}-gcr"
  dns_name    = "gcr.io."
  description = "Resolve gcr.io to the Private Google Access VIP."
  visibility  = "private"

  private_visibility_config {
    networks {
      network_url = google_compute_network.main.id
    }
  }

  depends_on = [google_project_service.required]
}

resource "google_dns_record_set" "gcr" {
  name         = "gcr.io."
  managed_zone = google_dns_managed_zone.gcr.name
  type         = "A"
  ttl          = 300
  rrdatas      = local.private_google_access_ips
}

resource "google_dns_record_set" "gcr_wildcard" {
  name         = "*.gcr.io."
  managed_zone = google_dns_managed_zone.gcr.name
  type         = "CNAME"
  ttl          = 300
  rrdatas      = ["gcr.io."]
}

resource "google_dns_managed_zone" "pkg_dev" {
  name        = "${var.name_prefix}-pkg-dev"
  dns_name    = "pkg.dev."
  description = "Resolve pkg.dev to the Private Google Access VIP."
  visibility  = "private"

  private_visibility_config {
    networks {
      network_url = google_compute_network.main.id
    }
  }

  depends_on = [google_project_service.required]
}

resource "google_dns_record_set" "pkg_dev" {
  name         = "pkg.dev."
  managed_zone = google_dns_managed_zone.pkg_dev.name
  type         = "A"
  ttl          = 300
  rrdatas      = local.private_google_access_ips
}

resource "google_dns_record_set" "pkg_dev_wildcard" {
  name         = "*.pkg.dev."
  managed_zone = google_dns_managed_zone.pkg_dev.name
  type         = "CNAME"
  ttl          = 300
  rrdatas      = ["pkg.dev."]
}
