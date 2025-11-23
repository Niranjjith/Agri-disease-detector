const express = require('express');
const router = express.Router();
const multer = require('multer');
const axios = require('axios');

const upload = multer({ storage: multer.memoryStorage() });

// Upload detection result
router.post('/', async (req, res) => {
  try {
    const detection = req.body;
    // Save to database
    // const saved = await Detection.create(detection);
    
    // Emit real-time update via WebSocket
    const { io } = require('../server');
    io.to(`farm-${detection.farmId || 'default'}`).emit('new-detection', detection);
    
    res.json({ success: true, detection });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

// Get detection history
router.get('/:farmId', async (req, res) => {
  try {
    const { farmId } = req.params;
    // const detections = await Detection.find({ farmId }).sort({ timestamp: -1 });
    res.json({ detections: [] });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

// Real-time prediction via AI model
router.post('/predict', upload.single('file'), async (req, res) => {
  try {
    if (!req.file) {
      return res.status(400).json({ error: 'No file uploaded' });
    }

    const FormData = require('form-data');
    const formData = new FormData();
    formData.append('file', req.file.buffer, {
      filename: req.file.originalname || 'image.jpg',
      contentType: req.file.mimetype || 'image/jpeg',
    });

    const response = await axios.post(
      `${process.env.AI_MODEL_URL || 'http://localhost:8000'}/predict`,
      formData,
      {
        headers: {
          ...formData.getHeaders(),
        },
      }
    );

    res.json(response.data);
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

module.exports = router;

