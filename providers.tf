provider "vkcs" {
  auth_url   = "https://msk.cloud.vk.com/infra/identity/v3/"
  username   = var.username
  password   = var.password
  project_id = var.project_id
  region     = var.region
}
