const admin = require("firebase-admin");
const axios = require("axios");
const fs = require("fs");

// Load service account JSON key file
const serviceAccount = require("./service_account.json");

// Initialize Firebase Admin SDK with explicit credentials
admin.initializeApp({
    credential: admin.credential.cert(serviceAccount)
});

async function sendNotification() {
    try {
        // Get access token using the initialized admin SDK
        const token = await getAccessToken();
        
        // Save token to a file
        fs.writeFileSync("access_token.txt", token);

        const fcmDeviceToken = 'eTd4-jLjS5mkPhY36cKWDB:APA91bGqX3sZ636f-Dq948N_cu3sSDRn2hwNI04lrGayVrme8xf-WotoLZoHHKyqcKbLnwMH6mVoFgKuyoDLVUj-GJ3CJ-VNQkTErGi1dQAfjZQXY-eU4dg';
        const projectId = "reco-system-83654";
        const url = `https://fcm.googleapis.com/v1/projects/${projectId}/messages:send`;

        const messagePayload = {
            message: {
                token: fcmDeviceToken,
                notification: {
                    title: "New message from elainesmith",
                    body: "Hi is this product still available? :)"
                },
                data: { type: "chat" },
                android: {
                    priority: "high",
                    notification: { channel_id: "high_importance_channel" }
                }
            }
        };

        const headers = {
            "Authorization": `Bearer ${token}`,
            "Content-Type": "application/json"
        };

        const response = await axios.post(url, messagePayload, { headers });
        console.log("Message sent successfully:", response.data);
    } catch (error) {
        console.error("Error sending message:", error.response?.data || error.message);
    }
}

// Helper function to get access token
async function getAccessToken() {
    try {
        const token = await admin.credential.cert(serviceAccount).getAccessToken();
        return token.access_token;
    } catch (error) {
        throw new Error(`Failed to get access token: ${error.message}`);
    }
}

// Call the function to send a notification
sendNotification();
