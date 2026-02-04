#!/bin/bash

# Load claims data from mocks/claims.json to DynamoDB
TABLE_NAME="claims"
JSON_FILE="mocks/claims.json"

# Check if AWS CLI is installed
if ! command -v aws &> /dev/null; then
    echo "AWS CLI is not installed. Please install it first."
    exit 1
fi

# Check if JSON file exists
if [ ! -f "$JSON_FILE" ]; then
    echo "Claims JSON file not found: $JSON_FILE"
    exit 1
fi

# Read JSON and insert each record
jq -c '.[]' "$JSON_FILE" | while read -r claim; do
    id=$(echo "$claim" | jq -r '.Id')
    status=$(echo "$claim" | jq -r '.Status')
    note_path=$(echo "$claim" | jq -r '.NotePath')
    
    echo "Inserting claim ID: $id"
    
    aws dynamodb put-item \
        --table-name "$TABLE_NAME" \
        --item "{
            \"Id\": {\"N\": \"$id\"},
            \"Status\": {\"S\": \"$status\"},
            \"NotePath\": {\"S\": \"$note_path\"}
        }" \
        --no-cli-pager
    
    if [ $? -eq 0 ]; then
        echo "Successfully inserted claim ID: $id"
    else
        echo "Failed to insert claim ID: $id"
    fi
done

echo "Data loading completed."