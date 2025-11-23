const express = require('express');
const router = express.Router();
const admin = require('firebase-admin');
const path = require('path');
const fs = require('fs');

// Initialize Firebase Admin if not already initialized and config exists
let firebaseInitialized = false;
if (!admin.apps.length) {
  const firebaseConfigPath = path.join(__dirname, '../config/firebase-service-account.json');
  const firebaseConfigEnv = process.env.FIREBASE_SERVICE_ACCOUNT;
  
  try {
    if (fs.existsSync(firebaseConfigPath)) {
      admin.initializeApp({
        credential: admin.credential.cert(require(firebaseConfigPath)),
      });
      firebaseInitialized = true;
      console.log('Firebase Admin initialized from file');
    } else if (firebaseConfigEnv) {
      // Try to parse from environment variable (JSON string)
      const serviceAccount = JSON.parse(firebaseConfigEnv);
      admin.initializeApp({
        credential: admin.credential.cert(serviceAccount),
      });
      firebaseInitialized = true;
      console.log('Firebase Admin initialized from environment');
    } else {
      console.warn('Firebase service account not found. Push notifications will be disabled.');
      console.warn('To enable push notifications, add firebase-service-account.json to backend-api/src/config/');
    }
  } catch (error) {
    console.warn('Firebase initialization failed:', error.message);
    console.warn('Push notifications will be disabled.');
  }
} else {
  firebaseInitialized = true;
}

// Send push notification
router.post('/push', async (req, res) => {
  try {
    if (!firebaseInitialized) {
      return res.status(503).json({ 
        error: 'Firebase not configured. Push notifications are disabled.',
        success: false 
      });
    }

    const { token, title, body, data } = req.body;
    
    const message = {
      notification: {
        title,
        body,
      },
      data: data || {},
      token,
    };
    
    const response = await admin.messaging().send(message);
    
    res.json({ success: true, messageId: response });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

// Create alert
router.post('/', async (req, res) => {
  try {
    const alert = req.body;
    
    // Save to database
    // const saved = await Alert.create(alert);
    
    // Send push notification if token provided
    if (alert.fcmToken) {
      // Send notification
    }
    
    res.json({ success: true, alert });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

module.exports = router;

