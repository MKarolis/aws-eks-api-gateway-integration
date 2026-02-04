#!/bin/bash

# Load notes from mocks/notes.json to S3
BUCKET_NAME="cna-claims-notes"
JSON_FILE="mocks/notes.json"

# Check if AWS CLI is installed
if ! command -v aws &> /dev/null; then
    echo "AWS CLI is not installed. Please install it first."
    exit 1
fi

# Check if JSON file exists
if [ ! -f "$JSON_FILE" ]; then
    echo "Notes JSON file not found: $JSON_FILE"
    exit 1
fi

# Read JSON and upload each note
jq -c '.[]' "$JSON_FILE" | while read -r note; do
    path=$(echo "$note" | jq -r '.path')
    content=$(echo "$note" | jq -r '.content')
    
    echo "Uploading note: $path"
    
    echo "$content" | aws s3 cp - "s3://$BUCKET_NAME/$path" --no-cli-pager
    
    if [ $? -eq 0 ]; then
        echo "Successfully uploaded: $path"
    else
        echo "Failed to upload: $path"
    fi
done

echo "Notes upload completed."