export async function handler(event) {
    console.log("ALERT RECEIVED:", JSON.stringify(event, null, 2));
    return { statusCode: 200, body: "Alert logged" };
}