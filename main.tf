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
  region  = var.region # デフォルトのリージョン（GCEとかCloudRunのデフォルトリージョン。CloudStorageとか自動適用されないものもある。）
}

# resource ブロックについて
# resource "<リソース種別>" "<Terraform内の名前>"
# 例えば、"google_storage_bucket" "json_bucket" は、
# リソース種別が "google_storage_bucket" すなわちCloudStorageで、
# Terraform内での名前が "json_bucket" ということ。

# バケットの作成
resource "google_storage_bucket" "json_bucket" {
  name     = var.bucket_name
  location = var.region # CloudStorageはリージョン設定が必須
  uniform_bucket_level_access = true # 権限管理をIAMで行う
  public_access_prevention    = "enforced" # 一般公開しない
}

# バックエンドバケットの作成
resource "google_compute_backend_bucket" "json_backend" {
  name        = "json-backend"
  bucket_name = google_storage_bucket.json_bucket.name
  enable_cdn  = true
}