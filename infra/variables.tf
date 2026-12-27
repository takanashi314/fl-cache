variable "project_id" {
  description = "デプロイ先のプロジェクトID"
  type        = string
}

variable "region" {
  description = "Cloud Run と Artifact Registry のリージョン"
  type        = string
  default     = "asia-northeast1"
}

variable "service_name" {
  description = "Cloud Run のサービス名"
  type        = string
  default     = "fl-cache"
}

variable "github_repository_id" {
  description = "デプロイを許可する GitHub リポジトリの数値ID(名前と違い、改名や再作成で他人に渡らない)"
  type        = string
  default     = "1506734559" # takanashi314/fl-cache
}

variable "max_instances" {
  description = "最大インスタンス数(料金の上限を抑える)"
  type        = number
  default     = 3
}
