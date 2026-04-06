// Mock services for sandbox
const dynamo = {
  put: async ({ TableName, Item }) => {
    console.log(`[DynamoDB PUT] ${TableName}`, Item);
  },
};

const s3 = {
  putObject: async ({ Bucket, Key, Body }) => {
    console.log(`[S3 PUT] ${Bucket}/${Key}`, Body);
  },
};

export async function handler(event) {
  console.log("Worker received SQS event:", JSON.stringify(event, null, 2));

  for (const record of event.Records || []) {
    const { id, amount, currency } = JSON.parse(record.body);

    try {
      console.log(`Processing payment ${id}`);

      // Simulate external payment provider
      const success = simulatePaymentProcessing(id);

      if (!success) {
        throw new Error("Payment provider failure");
      }

      // Write to processed table
      await dynamo.put({
        TableName: process.env.PAYMENTS_PROCESSED_TABLE || "payments_processed",
        Item: {
          id,
          amount,
          currency,
          status: "processed",
          processedAt: new Date().toISOString(),
        },
      });

      // Store receipt
      await s3.putObject({
        Bucket: process.env.RECEIPTS_BUCKET || "receipts-bucket",
        Key: `${id}.json`,
        Body: JSON.stringify({
          id,
          amount,
          currency,
          status: "processed",
          processedAt: new Date().toISOString(),
        }),
      });

      console.log(`Payment ${id} successfully processed`);

    } catch (err) {
      console.error(`Payment ${id} failed:`, err.message);

      // Let Lambda fail so SQS retry + DLQ kicks in
      throw err;
    }
  }
}

// Simulate real-world flakiness
function simulatePaymentProcessing(id) {
  // 80% success rate
  return Math.random() > 0.2;
}