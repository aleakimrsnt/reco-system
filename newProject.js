
const admin = require('firebase-admin');

const serviceAccount = require("./service_account.json");

admin.initializeApp({
  credential: admin.credential.cert(serviceAccount)
});

const db = admin.firestore();

// Function to insert a document into "DIY Projects"
async function addDIYProject(documentId, data) {
  try {
    await db.collection('DIY Projects').doc(documentId).set(data);
    console.log('Document successfully written!');
  } catch (error) {
    console.error('Error writing document: ', error);
  }
}

// Example usage
const documentId = 'Pet Bottle Neck (Parol)'; // Replace with your desired document ID
const diyProjectData = {
  category: 'pet-bottles',
  desc: 'It is a festive, eco-friendly lantern made from recycled plastic bottles, typically used in the Philippines to celebrate Christmas. By transforming plastic bottles into colorful star-shaped lanterns, this project helps reduce waste and adds a unique, radiant glow to holiday decorations.',
  materials: ['2 Plastic Bottle', 'Cutter/Scissors', 'Masking Tape/Tape', 'Wires'],
  name: 'Bottle Neck Parol',
  steps: [
    'Cut the base of the bottles and save the other halves for later.',
    'Cut around 20 vertical strips around each bottle but leave at least 2 inches at the bottom. Make sure that each bottle base have equal amount of strips.',
    'Fold the strips backward to make a flower like structure.',
    'Glue the bottom of the bottle bases together.',
    'Then, tape aligned pairs of strips.',
    'To form a star, tape the pairs of strips by 5.',
    'Next, attach some wires to the 2 ends of star edges and attach the bottle necks.',
    'Tie wire to the top-most edge of the star to serve as a hanger.',
    'Decorate the parol based on your liking.'
  ],
    
  stepsTitle: [
    'Cut base',
    'Cut strips',
    'Fold sripts',
    'Glue together',
    'Tape strips',
    'Tape pairs',
    'Attach necks',
    'Tie wire',
    'Decorate'
  ],

  tags: 'bottle-neck',

  image: 'https://i.pinimg.com/originals/81/18/c1/8118c1a2febdc99fa8cb1e9d743d355b.jpg',
  demo: ['1', '2', '3', '4', '5', '6', '7', '8', '9'],
  tips: 'For a brighter glow, use clear PET bottles and reflective decorative materials to amplify the light.',
  
};




// Call the function
addDIYProject(documentId, diyProjectData);
