# Premium Agricultural Disease Detection App

A comprehensive, real-time agricultural disease detection application with advanced features including live camera detection, weather-based forecasting, satellite monitoring, and expert consultation.

## 🌟 Features

### 1. Real-time Disease Detection
- **Live Camera Stream**: Continuous disease detection through live camera feed
- **Bounding Box Detection**: Visual indicators showing detected disease areas
- **TensorFlow Lite**: On-device inference for fast, offline-capable detection
- **Streaming Support**: Optional backend streaming for enhanced accuracy

### 2. Real-time Weather-based Disease Risk Forecasting
- **Weather API Integration**: Real-time weather data from OpenWeatherMap
- **Risk Calculation**: Disease probability based on:
  - Humidity levels
  - Temperature ranges
  - Rainfall patterns
  - Wind speed
- **Automated Alerts**: Push notifications when risk thresholds are crossed
- **7-Day Forecast**: Extended weather and risk predictions

### 3. Real-time Crop Health Monitoring (NDVI)
- **Satellite Integration**: Google Earth Engine / Sentinel-2 NDVI monitoring
- **Map Visualization**: Interactive map showing vegetation stress zones
- **Color-coded Zones**: Visual representation of crop health status
- **Stress Alerts**: Automatic warnings for abnormal vegetation zones

### 4. Real-time Push Alerts
- **Pest Outbreak Alerts**: Geolocation-based pest warnings
- **Fertilizer Reminders**: Scheduled fertilizer application notifications
- **Climate Warnings**: Sudden climate change alerts
- **Disease Alerts**: High-confidence detection notifications

### 5. Real-time Farm Analytics Dashboard
- **IoT Sensor Integration**: Live readings from:
  - Soil moisture sensors
  - pH sensors
  - Temperature sensors
  - EC (Electrical Conductivity) sensors
- **Live Graphs**: Real-time data visualization
- **Irrigation Prediction**: AI-powered irrigation needs calculation
- **Trend Analysis**: Historical data tracking

### 6. Multi-user Collaboration
- **Cooperative Farms**: Share alerts, findings, and recommendations in real-time
- **Team Management**: Add and manage farm collaborators
- **Shared Alerts**: Real-time alert sharing across team members
- **Role-based Access**: Different permission levels for team members

### 7. Offline + Auto-sync
- **Offline Detection**: Full functionality without internet connection
- **TFLite Models**: Local inference using TensorFlow Lite
- **Auto-sync**: Automatic data synchronization when network available
- **Queue Management**: Intelligent offline queue with size limits

### 8. Real-time Expert Consultation
- **AI Chatbot**: Intelligent triage for common agricultural questions
- **Human Experts**: Connect with real agronomists via chat
- **WhatsApp-like Interface**: Familiar chat UI for easy communication
- **Real-time Messaging**: WebSocket-based instant messaging

## 🏗️ Architecture

### Mobile App (Flutter)
- **Framework**: Flutter 3.0+
- **State Management**: Provider + Riverpod
- **Local Storage**: SQLite (sqflite) + Hive
- **Real-time**: WebSocket + Socket.IO
- **Maps**: Google Maps Flutter
- **ML**: TensorFlow Lite

### Backend API (Node.js)
- **Framework**: Express.js
- **Real-time**: Socket.IO
- **Database**: MongoDB (Mongoose)
- **Notifications**: Firebase Cloud Messaging
- **File Upload**: Multer

### AI Model Service (Python)
- **Framework**: FastAPI
- **ML Framework**: TensorFlow Lite
- **Real-time**: WebSocket support
- **Streaming**: Frame-by-frame prediction

## 📱 Installation

### Prerequisites
- Flutter SDK 3.0+
- Node.js 18+
- Python 3.9+
- MongoDB
- Firebase project (for push notifications)

### Mobile App Setup

```bash
cd mobile-app
flutter pub get
flutter run
```

### Backend API Setup

```bash
cd backend-api
npm install
npm start
```

### AI Model Service Setup

```bash
cd ai-model
pip install -r requirements.txt
python app.py
```

## 🔧 Configuration

### Environment Variables

#### Backend API (.env)
```
MONGODB_URI=mongodb://localhost:27017/agri-disease
PORT=3000
WEATHER_API_KEY=your_openweathermap_api_key
AI_MODEL_URL=http://localhost:8000
```

#### Mobile App (lib/core/constants/app_constants.dart)
Update the API endpoints and keys in `app_constants.dart`:
- `baseUrl`: Your backend API URL
- `weatherApiKey`: OpenWeatherMap API key
- `wsUrl`: WebSocket URL

## 📂 Project Structure

```
agri-disease-detection/
├── mobile-app/              # Flutter mobile application
│   ├── lib/
│   │   ├── core/           # Theme, constants, utilities
│   │   ├── features/       # Feature modules
│   │   │   ├── camera/     # Real-time camera detection
│   │   │   ├── weather/    # Weather forecasting
│   │   │   ├── satellite/  # NDVI monitoring
│   │   │   ├── analytics/  # Farm analytics
│   │   │   ├── collaboration/ # Team collaboration
│   │   │   └── consultation/ # Expert chat
│   │   ├── data/           # Data layer (local/remote)
│   │   ├── services/       # Services (notifications, etc.)
│   │   └── state/          # State management
│   └── pubspec.yaml
├── backend-api/            # Node.js backend
│   ├── src/
│   │   ├── routes/         # API routes
│   │   ├── modules/        # Business logic
│   │   └── server.js       # Main server file
│   └── package.json
└── ai-model/              # Python AI service
    ├── app.py             # FastAPI application
    ├── trained-models/    # TFLite models
    └── requirements.txt
```

## 🚀 Key Technologies

- **Flutter**: Cross-platform mobile development
- **TensorFlow Lite**: On-device machine learning
- **FastAPI**: High-performance Python API
- **Socket.IO**: Real-time bidirectional communication
- **MongoDB**: NoSQL database
- **Firebase**: Push notifications
- **Google Maps**: Map visualization
- **OpenWeatherMap**: Weather data API

## 📝 API Endpoints

### Detection
- `POST /api/detections` - Upload detection result
- `POST /api/detections/predict` - Real-time prediction
- `GET /api/detections/:farmId` - Get detection history

### Weather
- `GET /api/weather/:lat/:lon` - Get weather data
- `POST /api/weather/disease-risk` - Calculate disease risk

### Satellite
- `GET /api/satellite/ndvi` - Get NDVI data

### Sensors
- `GET /api/sensors/:farmId` - Get sensor data

### Collaboration
- `GET /api/collaborations/:farmId` - Get collaborators
- `POST /api/collaborations/share` - Share alert

### Chat
- `GET /api/chat/:conversationId` - Get messages
- `POST /api/chat/send` - Send message

## 🎨 Premium UI Features

- **Modern Design System**: Custom theme with premium colors
- **Glassmorphism**: Modern glass-effect UI elements
- **Smooth Animations**: Flutter Animate for polished transitions
- **Responsive Layout**: Adaptive UI for different screen sizes
- **Dark Mode Support**: Full dark theme implementation

## 🔐 Security

- JWT authentication (to be implemented)
- Encrypted local storage
- Secure API communication (HTTPS)
- Firebase security rules

## 📄 License

This project is licensed under the MIT License.

## 🤝 Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

## 📧 Support

For support, email support@agridisease.com or open an issue in the repository.

