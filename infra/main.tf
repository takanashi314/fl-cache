resource "google_project_service" "apis" {
  for_each = toset([
    "artifactregistry.googleapis.com",
    "iam.googleapis.com",
    "iamcredentials.googleapis.com",
    "run.googleapis.com",
    "sts.googleapis.com",
  ])

  service            = each.value
  disable_on_destroy = false
}

# ---------- コンテナイメージの保管場所 ----------

resource "google_artifact_registry_repository" "app" {
  repository_id = var.service_name
  location      = var.region
  format        = "DOCKER"

  # 直近10個を残し、30日より古いものを消す
  cleanup_policies {
    id     = "keep-recent"
    action = "KEEP"
    most_recent_versions {
      keep_count = 10
    }
  }
  cleanup_policies {
    id     = "delete-old"
    action = "DELETE"
    condition {
      older_than = "2592000s"
    }
  }

  depends_on = [google_project_service.apis]
}

# ---------- Cloud Run ----------

# アプリの実行用アカウント。Google Cloud の API を使わないので権限は付けない。
# (指定しないと、権限が広いことのある既定のアカウントで動いてしまう)
resource "google_service_account" "runtime" {
  account_id   = "${var.service_name}-run"
  display_name = "${var.service_name} runtime"

  depends_on = [google_project_service.apis]
}

resource "google_cloud_run_v2_service" "app" {
  name                = var.service_name
  location            = var.region
  ingress             = "INGRESS_TRAFFIC_ALL"
  deletion_protection = false # データを持たず、いつでも作り直せるため

  template {
    service_account                  = google_service_account.runtime.email
    max_instance_request_concurrency = 8 # gunicorn.conf.py の threads と揃える
    timeout                          = "30s"

    scaling {
      min_instance_count = 0
      max_instance_count = var.max_instances
    }

    containers {
      # 初回作成用の仮イメージ。以後は GitHub Actions が差し替える
      image = "us-docker.pkg.dev/cloudrun/container/hello"

      resources {
        limits = {
          cpu    = "1"
          memory = "512Mi"
        }
        cpu_idle          = true # リクエスト処理中だけ課金する
        startup_cpu_boost = true
      }
    }
  }

  # 「どのイメージを何%流すか」は GitHub Actions が管理し、Terraform は触らない。
  # template[0].revision は無視しないこと。gcloud が付けた既存のリビジョン名を
  # そのまま送ってしまい、設定を変更したときに名前の重複で失敗する。
  lifecycle {
    ignore_changes = [
      client,
      client_version,
      template[0].containers[0].image,
      traffic,
    ]
  }

  depends_on = [google_project_service.apis]
}

# 誰でも見られるように公開する
resource "google_cloud_run_v2_service_iam_member" "public" {
  name     = google_cloud_run_v2_service.app.name
  location = google_cloud_run_v2_service.app.location
  role     = "roles/run.invoker"
  member   = "allUsers"
}
