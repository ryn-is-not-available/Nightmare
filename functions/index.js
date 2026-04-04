const functions = require('firebase-functions');
const admin = require('firebase-admin');
admin.initializeApp();

// Trigger automatically when a new document is created in the 'stories' collection
exports.notifyNewStory = functions.firestore
  .document('stories/{storyId}')
  .onCreate(async (snap, context) => {
    
    // 1. Grab the new story data
    const newStory = snap.data();
    const storyTitle = newStory.title || "A new nightmare awaits";

    // 2. Fetch all user FCM tokens from the 'users' collection
    const tokensSnapshot = await admin.firestore().collection('users').get();
    
    // Extract just the token strings (ignoring any users that don't have a token yet)
    const tokens = tokensSnapshot.docs
        .map(doc => doc.data().token)
        .filter(token => token !== undefined && token !== null);

    // If nobody has notifications on, just stop
    if (tokens.length === 0) {
      console.log("No tokens found. Skipping notification.");
      return null;
    }

    // 3. Build the notification
    const message = {
      notification: {
        title: "Nightmare Daily 🩸",
        body: `The sun has shifted. "${storyTitle}" is now unlocked.`,
      },
      tokens: tokens
    };

    // 4. Send to everyone
    try {
      const response = await admin.messaging().sendEachForMulticast(message);
      console.log(`Successfully sent ${response.successCount} notifications!`);
    } catch (error) {
      console.error("Error sending push notifications:", error);
    }

    return null;
  });