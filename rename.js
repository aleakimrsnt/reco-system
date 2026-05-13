const admin = require('firebase-admin');
const serviceAccount = require("./service_account.json");

admin.initializeApp({
  credential: admin.credential.cert(serviceAccount)
});

const db = admin.firestore();

async function rename() {
    const oldDocRef = db.collection('DIY Projects').doc('Plastic Bag - Rug');
const newDocRef = db.collection('DIY Projects').doc('Plastic Bag (Rug)');

// Get the data from the old document
oldDocRef.get().then(doc => {
  if (doc.exists) {
    // Set the data to the new document
    newDocRef.set(doc.data())
      .then(() => {
        // After successfully setting the new document, delete the old document
        oldDocRef.delete()
          .then(() => {
            console.log("Document renamed successfully!");
          })
          .catch(error => {
            console.error("Error deleting old document: ", error);
          });
      })
      .catch(error => {
        console.error("Error creating new document: ", error);
      });
  } else {
    console.log("Document not found!");
  }
});

}

// Execute the function
rename();
