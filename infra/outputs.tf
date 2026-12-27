output "service_url" {
  description = "公開URL"
  value       = google_cloud_run_v2_service.app.uri
}

# GitHub の Settings > Secrets and variables > Actions > Variables に登録する値
output "github_variables" {
  value = {
    GCP_REGION                     = var.region
    GCP_SERVICE                    = google_cloud_run_v2_service.app.name
    GCP_IMAGE                      = "${var.region}-docker.pkg.dev/${var.project_id}/${google_artifact_registry_repository.app.repository_id}/app"
    GCP_PROJECT_ID                 = var.project_id
    GCP_DEPLOYER_SERVICE_ACCOUNT   = google_service_account.deployer.email
    GCP_WORKLOAD_IDENTITY_PROVIDER = google_iam_workload_identity_pool_provider.github.name
  }
}
