provider "google" {
  project = "muskaann-project" # <--- PUT YOUR REAL PROJECT ID HERE
  region  = "us-central1"
}

# 1. Enable Required Services
resource "google_project_service" "run" { service = "run.googleapis.com" }
resource "google_project_service" "build" { service = "cloudbuild.googleapis.com" }
resource "google_project_service" "artifact" { service = "artifactregistry.googleapis.com" }

# 2. Artifact Registry (Stores your Docker Images)
resource "google_artifact_registry_repository" "repo" {
  location      = "us-central1"
  repository_id = "fatima-repo"
  format        = "DOCKER"
  depends_on    = [google_project_service.artifact]
}

# 3. Cloud Build Trigger (CI/CD Pipeline)
# This watches your GitHub repo and builds the image automatically
resource "google_cloudbuild_trigger" "trigger" {
  name = "fatima-build-trigger"
  location = "us-central1"

  github {
    owner = "Muskaan-30"         # <--- YOUR GITHUB USERNAME
    name  = "deploy-assignment3-gcp" # <--- WE WILL CREATE THIS REPO NEXT
    push { branch = "^main$" }
  }

  build {
    step {
      name = "gcr.io/cloud-builders/docker"
      args = ["build", "-t", "us-central1-docker.pkg.dev/$PROJECT_ID/fatima-repo/app:latest", "."]
    }
    step {
      name = "gcr.io/cloud-builders/docker"
      args = ["push", "us-central1-docker.pkg.dev/$PROJECT_ID/fatima-repo/app:latest"]
    }
    images = ["us-central1-docker.pkg.dev/$PROJECT_ID/fatima-repo/app:latest"]
  }
  depends_on = [google_artifact_registry_repository.repo]
}

# 4. Cloud Run Service (The Application)
resource "google_cloud_run_service" "app" {
  name     = "fatima-service"
  location = "us-central1"

  template {
    spec {
      containers {
        image = "us-central1-docker.pkg.dev/${var.project_id}/fatima-repo/app:latest"
        ports {
          container_port = 5000
        }
      }
    }
  }
  traffic {
    percent         = 100
    latest_revision = true
  }
}

# 5. Public Access (Allow everyone to see the website)
resource "google_cloud_run_service_iam_member" "public" {
  service  = google_cloud_run_service.app.name
  location = google_cloud_run_service.app.location
  role     = "roles/run.invoker"
  member   = "allUsers"
}

output "url" { value = google_cloud_run_service.app.status[0].url }
variable "project_id" { default = "REPLACE_WITH_PROJECT_ID" } # <--- AND HERE