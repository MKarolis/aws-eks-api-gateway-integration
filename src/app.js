const express = require('express');
const { DynamoDBClient, GetItemCommand } = require('@aws-sdk/client-dynamodb');
const { S3Client, GetObjectCommand } = require('@aws-sdk/client-s3');
const { BedrockRuntimeClient, InvokeModelCommand } = require('@aws-sdk/client-bedrock-runtime');
const { unmarshall } = require('@aws-sdk/util-dynamodb');

const app = express();
const port = process.env.PORT || 3000;

const dynamoClient = new DynamoDBClient({ region: process.env.AWS_REGION || 'us-east-1' });
const s3Client = new S3Client({ region: process.env.AWS_REGION || 'us-east-1' });
const bedrockClient = new BedrockRuntimeClient({ region: process.env.AWS_REGION || 'us-east-1' });

app.use(express.json());

app.get('/api/test', (req, res) => {
  res.send('Claims app is running!');
});

app.get('/api/claims/:id', async (req, res) => {
  try {
    const { id } = req.params;
    console.info(`Fetching claim with ID: ${id}`);

    const command = new GetItemCommand({
      TableName: 'claims',
      Key: { Id: { N: id } }
    });
    
    const result = await dynamoClient.send(command);
    
    if (!result.Item) {
      return res.status(404).json({ error: 'Claim not found' });
    }
    
    const claim = unmarshall(result.Item);
    res.json(claim);
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

app.get('/api/claims/:id/summarize', async (req, res) => {
  try {
    const { id } = req.params;
    console.info(`Summarizing claim with ID: ${id}`);

    const getItemCommand = new GetItemCommand({
      TableName: 'claims',
      Key: { Id: { N: id } }
    });
    
    const claimResult = await dynamoClient.send(getItemCommand);
    
    if (!claimResult.Item) {
      return res.status(404).json({ error: 'Claim not found' });
    }
    
    const claim = unmarshall(claimResult.Item);
    
    const getObjectCommand = new GetObjectCommand({
      Bucket: 'cna-claims-notes',
      Key: claim.NotePath
    });
    
    const s3Result = await s3Client.send(getObjectCommand);
    const noteContent = await s3Result.Body.transformToString();
    
    const prompt = `Analyze this insurance claim note and provide:
1. Overall summary
2. Customer-facing summary
3. Adjuster-focused summary
4. Recommended next step

Claim Note: ${noteContent}. Provide the response in JSON format with keys: overall_summary, customer_summary, adjuster_summary, next_step. The output should be raw JSON, without any markdown formatting.`;
    
    const bedrockCommand = new InvokeModelCommand({
      modelId: 'google.gemma-3-12b-it',
      body: JSON.stringify({
        messages: [{ role: 'user', content: prompt }],
        textGenerationConfig: {
          maxTokenCount: 1024,
          temperature: 0.3
        }
      })
    });
    
    const bedrockResult = await bedrockClient.send(bedrockCommand);
    const responseBody = JSON.parse(new TextDecoder().decode(bedrockResult.body));
    
    const generatedText = responseBody.choices[0].message.content;
    const sanitizedText = generatedText.replace(/^```[a-zA-Z]*\n/, '').replace(/\n```$/, '').trim();
    
    let result;

    try {
      result = JSON.parse(sanitizedText);
    } catch (e) {
      console.error('Error parsing JSON from Bedrock response:', e);
      result = {summary: sanitizedText};
    }

    res.json({
      claimId: id,
      note: noteContent,
      ...result
    });
    
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

app.listen(port, () => {
  console.log(`Claims app listening on port ${port}`);
});