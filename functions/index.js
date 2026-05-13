const admin = require("firebase-admin");

admin.initializeApp();
const db = admin.firestore();

async function getAccessToken() {
    try {
        const token = await admin.credential.applicationDefault().getAccessToken();
        return token.access_token;
    } catch (error) {
        throw new Error(`Failed to get access token: ${error.message}`);
    }
}

exports.storeAccessToken = async (req, res) => {
    try {
        const token = await getAccessToken();
        await db.collection("tokens").doc("accessToken").set({ 
            token, 
            timestamp: admin.firestore.FieldValue.serverTimestamp() 
        });
        res.status(200).json({ success: true, message: "Token stored successfully." });
    } catch (error) {
        res.status(500).json({ success: false, error: error.message });
    }
};
