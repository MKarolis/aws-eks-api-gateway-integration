# Claims Processing API

## Setup
```bash
cd src
npm install
```

## Environment Variables
Set AWS_REGION if different from us-east-1

## Run
```bash
npm start
```

## API Endpoints

### GET /claims/{id}
Returns claim information from DynamoDB

### POST /claims/{id}/summarize  
Generates AI-powered summaries using Amazon Bedrock (Titan Text)