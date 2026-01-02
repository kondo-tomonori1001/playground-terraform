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

# バケットの作成
resource "google_storage_bucket" "json_bucket" {
  name     = var.bucket_name
  location = var.region # CloudStorageはリージョン設定が必須
  uniform_bucket_level_access = true # 権限管理をIAMで行う
  public_access_prevention    = "enforced" # 一般公開しない
}