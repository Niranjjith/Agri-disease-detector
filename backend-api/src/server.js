const express = require('express');
const cors = require('cors');
const http = require('http');
const socketIo = require('socket.io');
const mongoose = require('mongoose');
require('dotenv').config();

const app = express();
const server = http.createServer(app);
const io = socketIo(server, {
  cors: {
    origin: '*',
    methods: ['GET', 'POST'],
  },
});

// Middleware
app.use(cors());
app.use(express.json());
app.use(express.urlencoded({ extended: true }));

// Database connection
mongoose.connect(process.env.MONGODB_URI || 'mongodb://localhost:27017/agri-disease', {
  useNewUrlParser: true,
  useUnifiedTopology: true,
});

// Routes
app.use('/api/detections', require('./routes/detections.routes'));
app.use('/api/weather', require('./routes/weather.routes'));
app.use('/api/satellite', require('./routes/satellite.routes'));
app.use('/api/sensors', require('./routes/sensors.routes'));
app.use('/api/collaborations', require('./routes/collaborations.routes'));
app.use('/api/chat', require('./routes/chat.routes'));
app.use('/api/alerts', require('./routes/alerts.routes'));

// WebSocket connections
io.on('connection', (socket) => {
  console.log('Client connected:', socket.id);

  socket.on('join-farm', (farmId) => {
    socket.join(`farm-${farmId}`);
    console.log(`Client ${socket.id} joined farm ${farmId}`);
  });

  socket.on('disconnect', () => {
    console.log('Client disconnected:', socket.id);
  });
});

// Health check
app.get('/health', (req, res) => {
  res.json({ status: 'ok', timestamp: new Date().toISOString() });
});

const PORT = process.env.PORT || 3000;
server.listen(PORT, () => {
  console.log(`Server running on port ${PORT}`);
});

module.exports = { app, io };

