const functions = require("firebase-functions");
const admin = require("firebase-admin");

admin.initializeApp();

// Function to send notification when WaterFlow Status becomes "ON"
exports.notifyWaterOn = functions.database
  .ref("/WaterFlow/Status")
  .onUpdate(async (change, context) => {
    const beforeStatus = change.before.val();
    const afterStatus = change.after.val();

    // Trigger only when status changes to "ON"
    if (beforeStatus !== "ON" && afterStatus === "ON") {
      const payload = {
        notification: {
          title: "💧 Water Flow Started",
          body: "Water flow is now ON!",
        },
        data: {
          screen: "history", // Optional: navigate to History screen
        },
      };

      try {
        // Get all FCM tokens from Firestore
        const tokensSnapshot = await admin
          .firestore()
          .collection("UsersTokens")
          .get();

        const tokens = tokensSnapshot.docs.map((doc) => doc.id);

        if (tokens.length === 0) {
          console.log("No FCM tokens found.");
          return null;
        }

        // Send notifications
        const response = await admin.messaging().sendToDevice(tokens, payload);
        console.log("Notifications sent successfully:", response.successCount);
      } catch (error) {
        console.error("Error sending notifications:", error);
      }
    }

    return null;
  });
