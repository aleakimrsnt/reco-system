const admin = require("firebase-admin");

// Load service account key
const serviceAccount = require("./service_account.json");

admin.initializeApp({
    credential: admin.credential.cert(serviceAccount)
});

const db = admin.firestore();

async function getAccessToken() {
    try {
        const token = await admin.credential.cert(serviceAccount).getAccessToken();
        return token.access_token;
    } catch (error) {
        throw new Error(`Failed to get access token: ${error.message}`);
    }
}

async function storeAccessToken() {
    try {
        const token = await getAccessToken();
        await db.collection("tokens").doc("accessToken").set({
            token,
            timestamp: admin.firestore.FieldValue.serverTimestamp()
        }, { merge: true });  // Ensures it updates instead of replacing the document

        console.log("Access token updated successfully in Firestore.");
    } catch (error) {
        console.error("Error updating access token:", error.message);
    }
}

// Run the function
storeAccessToken();
