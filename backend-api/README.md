# Backend API - Agricultural Disease Detection

## Setup

1. Install dependencies:
```bash
npm install
```

2. Create a `.env` file in the root directory:
```
MONGODB_URI=mongodb://localhost:27017/agri-disease
PORT=3000
WEATHER_API_KEY=your_openweathermap_api_key
AI_MODEL_URL=http://localhost:8000
JWT_SECRET=your-secret-key
```

3. (Optional) For push notifications, add Firebase service account:
   - Copy `src/config/firebase-service-account.json.example` to `src/config/firebase-service-account.json`
   - Fill in your Firebase service account credentials
   - Or set `FIREBASE_SERVICE_ACCOUNT` environment variable with JSON string

## Running

Development mode:
```bash
npm run dev
```

Production mode:
```bash
npm start
```

## API Endpoints

- `GET /health` - Health check
- `POST /api/detections` - Upload detection result
- `POST /api/detections/predict` - Real-time prediction
- `GET /api/detections/:farmId` - Get detection history
- `GET /api/weather/:lat/:lon` - Get weather data
- `POST /api/weather/disease-risk` - Calculate disease risk
- `GET /api/satellite/ndvi` - Get NDVI data
- `GET /api/sensors/:farmId` - Get sensor data
- `GET /api/collaborations/:farmId` - Get collaborators
- `POST /api/collaborations/share` - Share alert
- `GET /api/chat/:conversationId` - Get chat messages
- `POST /api/chat/send` - Send message
- `POST /api/alerts/push` - Send push notification (requires Firebase)
- `POST /api/alerts` - Create alert

## WebSocket Events

- `join-farm` - Join a farm room for real-time updates
- `new-detection` - New disease detection
- `shared-alert` - Shared alert from collaborator
- `new-message` - New chat message

## Notes

- Firebase is optional. If not configured, push notifications will be disabled.
- MongoDB connection is required for full functionality.
- The AI model service should be running on the configured `AI_MODEL_URL`.


