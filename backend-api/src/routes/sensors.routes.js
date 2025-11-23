const express = require('express');
const router = express.Router();

// Get sensor data for a farm
router.get('/:farmId', async (req, res) => {
  try {
    const { farmId } = req.params;
    
    // Mock sensor data - in production, fetch from IoT database
    const mockSensors = [
      {
        id: 'sensor_1',
        sensor_type: 'soil_moisture',
        value: 45.5,
        unit: '%',
        timestamp: Date.now(),
      },
      {
        id: 'sensor_2',
        sensor_type: 'ph',
        value: 6.8,
        unit: '',
        timestamp: Date.now(),
      },
      {
        id: 'sensor_3',
        sensor_type: 'temperature',
        value: 25.3,
        unit: '°C',
        timestamp: Date.now(),
      },
      {
        id: 'sensor_4',
        sensor_type: 'ec',
        value: 1.2,
        unit: 'dS/m',
        timestamp: Date.now(),
      },
    ];
    
    res.json(mockSensors);
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

module.exports = router;

