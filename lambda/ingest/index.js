// Mock DynamoDB & SQS (sandbox-safe)
const dynamo = {
  put: ({ TableName, Item, ConditionExpression }) => {
    console.log(`DynamoDB PUT → ${TableName}`, Item);
    console.log("ConditionExpression:", ConditionExpression);
    return { promise: async () => {} };
  },
};

const sqs = {
  sendMessage: ({ QueueUrl, MessageBody }) => {
    console.log(`SQS SEND → ${QueueUrl}`, MessageBody);
    return { promise: async () => {} };
  },
};

export async function handler(event) {
  console.log("Incoming event:", event);

  const body = event.body ? JSON.parse(event.body) : event;

  const idempotencyKey =
    body.idempotencyKey || `auto-${Date.now()}`;

  const paymentId = idempotencyKey; // key = id

  try {
    // Prevent duplicates using DynamoDB condition
    await dynamo.put({
      TableName: process.env.PAYMENTS_TABLE || "payments_pending",
      Item: {
        id: paymentId,
        idempotencyKey,
        amount: body.amount,
        currency: body.currency,
        status: "pending",
        createdAt: new Date().toISOString(),
      },
      ConditionExpression: "attribute_not_exists(id)",
    }).promise();

    // Send to SQS
    await sqs.sendMessage({
      QueueUrl: process.env.QUEUE_URL || "mock-queue",
      MessageBody: JSON.stringify({
        id: paymentId,
        amount: body.amount,
        currency: body.currency,
      }),
    }).promise();

    return {
      statusCode: 200,
      body: JSON.stringify({ message: "Payment accepted", id: paymentId }),
    };

  } catch (err) {
    console.error("Duplicate or error:", err);

    return {
      statusCode: 200,
      body: JSON.stringify({
        message: "Duplicate ignored (idempotent)",
        id: paymentId,
      }),
    };
  }
}