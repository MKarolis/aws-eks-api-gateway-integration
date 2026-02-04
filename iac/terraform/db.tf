resource "aws_dynamodb_table" "claims_table" {
  name           = "claims"
  billing_mode   = "PROVISIONED"
  read_capacity  = 5
  write_capacity = 5

  hash_key = "Id"

  attribute {
    name = "Id"
    type = "N"
  }
}