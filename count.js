const admin = require('firebase-admin');
const serviceAccount = require("./service_account.json");

admin.initializeApp({
  credential: admin.credential.cert(serviceAccount)
});

const db = admin.firestore();

async function countDIYProjects() {
  try {
    const snapshot = await db.collection('DIY Projects').get();
    const totalProjects = snapshot.size;

    const categoryCount = {};
    const tagCount = {};

    snapshot.forEach(doc => {
      const data = doc.data();

      // Count by category
      const category = data.category || 'uncategorized';
      categoryCount[category] = (categoryCount[category] || 0) + 1;

      // Count by tag
      const tags = data.tags ? data.tags.split(',') : ['untagged'];
      tags.forEach(tag => {
        tagCount[tag.trim()] = (tagCount[tag.trim()] || 0) + 1;
      });
    });

    console.log(`Total Projects: ${totalProjects}`);
    console.log('Projects per Category:', categoryCount);
    console.log('Projects per Tag:', tagCount);

  } catch (error) {
    console.error('Error counting documents:', error);
  }
}

// Execute the function
countDIYProjects();
