resource "aws_ecr_repository" "claims_service_ecr_repo" {
  name = "claims-service"
  image_tag_mutability = "MUTABLE"

  image_scanning_configuration {
    scan_on_push = true
  }

  tags = {
    Name = "claims-service"
  }
}