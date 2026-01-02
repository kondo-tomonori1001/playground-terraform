terraform {
  required_version = ">= 1.5.0"

  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 5.0"
    }
  }
}

# GCPプロジェクトとの接続
provider "google" {
  project = var.project_id # プロジェクトID
  region  = var.region     # デフォルトのリージョン（GCEとかCloudRunのデフォルトリージョン。CloudStorageとか自動適用されないものもある。）
}

# resource ブロックについて
# resource "<リソース種別>" "<Terraform内の名前>"
# 例えば、"google_storage_bucket" "json_bucket" は、
# リソース種別が "google_storage_bucket" すなわちCloudStorageで、
# Terraform内での名前が "json_bucket" ということ。

# バケットの作成
resource "google_storage_bucket" "json_bucket" {
  name                        = var.bucket_name
  location                    = var.region # CloudStorageはリージョン設定が必須
  uniform_bucket_level_access = true       # 権限管理をIAMで行う
  public_access_prevention    = "inherited" # 一般公開
}

# バックエンドバケットの作成
resource "google_compute_backend_bucket" "json_backend" {
  name        = "json-backend"
  bucket_name = google_storage_bucket.json_bucket.name
  enable_cdn  = true
}

# URL Map（Backend Bucket を指定）の作成
# json-url-map という名前のURL Mapに来たリクエストを、json-backend というバックエンドバケットに転送する設定
resource "google_compute_url_map" "json_url_map" {
  name            = "json-url-map"
  default_service = google_compute_backend_bucket.json_backend.id
}

# HTTP Proxyの作成
# json-http-proxy という名前のHTTP Proxyに来たリクエストを、json-url-map というURL Mapに転送する設定
resource "google_compute_target_http_proxy" "json_http_proxy" {
  name    = "json-http-proxy"
  url_map = google_compute_url_map.json_url_map.id
}

# Forwarding Ruleの作成
# グローバルIPアドレスの80番ポートに来たリクエストを、json-http-proxy というHTTP Proxyに転送する設定
resource "google_compute_global_forwarding_rule" "json_http_rule" {
  name       = "json-http-rule"
  target     = google_compute_target_http_proxy.json_http_proxy.id
  port_range = "80"
}

# Cloud Storageへのアクセス許可
resource "google_storage_bucket_iam_member" "public_read" {
  bucket = google_storage_bucket.json_bucket.name
  role   = "roles/storage.objectViewer"
  member = "allUsers"
}

