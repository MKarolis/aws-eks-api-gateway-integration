resource "aws_ecr_repository" "claims_service_ecr_repo" {
  name = "claims-service"
  image_tag_mutability = "MUTABLE"
  tags = {
    Name = "claims-service"
  }
}