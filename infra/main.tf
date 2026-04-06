#Bucket to store website 
resource "google_storage_bucket" "website" {
  name     = "example-website-for-learning-terraform-jay"
  location = "US"
}
#Make new objects public
resource "google_storage_object_access_control" "public_rule" {
  object = google_storage_bucket_object.static_site_src.name
  bucket = google_storage_bucket.website.name
  entity = "allUsers"
  role   = "READER"

}

#Upload html file to bucket
resource "google_storage_bucket_object" "static_site_src" {
  name   = "index.html"
  source = "../website/index.html"
  bucket = google_storage_bucket.website.name
}
#reserve a static external IP address
resource "google_compute_global_address" "website_ip" {
  name = "website-terraform-learning-ip"
}

#get the managed DNS Zone 
data "google_dns_managed_zone" "dns_zone" {
  name = "terraform-gcp"
}

#Add ip address reserved to DNS
resource "google_dns_record_set" "website" {
  name         = "website.${data.google_dns_managed_zone.dns_zone.dns_name}"
  type         = "A"
  ttl          = 300
  managed_zone = data.google_dns_managed_zone.dns_zone.managed_zone_id
  rrdatas      = [google_compute_global_address.website_ip.address]
}
#Add the bucket as CDN backend
resource "google_compute_backend_bucket" "website_backend" {
  name        = "website-backend"
  bucket_name = google_storage_bucket.website.name
  description = "Container files needed for the website"
  enable_cdn  = true
}
#GCP URL MAp
resource "google_compute_url_map" "website" {
  name            = "website-url-map"
  default_service = google_compute_backend_bucket.website_backend.self_link
  host_rule {
    hosts        = ["*"]
    path_matcher = "allpaths"
  }
  path_matcher {
    name            = "allpaths"
    default_service = google_compute_backend_bucket.website_backend.self_link
  }
}

#GCP HTTP Proxy
resource "google_compute_target_http_proxy" "website" {
  name    = "terraform-website-target-proxy"
  url_map = google_compute_url_map.website.self_link

}
#GCP forwarding rule
resource "google_compute_global_forwarding_rule" "default" {
  name                  = "website-forwarding-rule"
  load_balancing_scheme = "EXTERNAL"
  ip_address            = google_compute_global_address.website_ip.address
  ip_protocol           = "TCP"
  port_range            = "80" #43 is recommened with ssl certificate
  target                = google_compute_target_http_proxy.website.self_link
}

