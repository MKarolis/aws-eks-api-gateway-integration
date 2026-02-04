resource "aws_codecommit_repository" "claims_app" {
  repository_name   = "claims-app"

  tags = {
    Name        = "claims-app"
    Project     = "CNA"
  }
}

output "codecommit_clone_url_http" {
  value = aws_codecommit_repository.claims_app.clone_url_http
}

output "codecommit_clone_url_ssh" {
  value = aws_codecommit_repository.claims_app.clone_url_ssh
}

output "codecommit_repository_name" {
  value = aws_codecommit_repository.claims_app.repository_name
}
