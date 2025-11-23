require('dotenv').config();

module.exports = {
  port: process.env.PORT || 3000,
  mongodbUri: process.env.MONGODB_URI || 'mongodb://localhost:27017/agri-disease',
  weatherApiKey: process.env.WEATHER_API_KEY,
  aiModelUrl: process.env.AI_MODEL_URL || 'http://localhost:8000',
  jwtSecret: process.env.JWT_SECRET || 'your-secret-key',
  firebaseServiceAccount: process.env.FIREBASE_SERVICE_ACCOUNT || './firebase-service-account.json',
};

