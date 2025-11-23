const express = require('express');
const router = express.Router();

// Get NDVI data (mock implementation - integrate with Google Earth Engine)
router.get('/ndvi', async (req, res) => {
  try {
    const { lat, lon } = req.query;
    
    // Mock NDVI data - in production, integrate with Google Earth Engine API
    const mockNdviData = {
      id: `ndvi_${Date.now()}`,
      average_ndvi: 0.45 + Math.random() * 0.3,
      zones: [
        {
          id: 'zone_1',
          ndvi: 0.3 + Math.random() * 0.4,
          coordinates: [
            { lat: parseFloat(lat) - 0.01, lng: parseFloat(lon) - 0.01 },
            { lat: parseFloat(lat) + 0.01, lng: parseFloat(lon) - 0.01 },
            { lat: parseFloat(lat) + 0.01, lng: parseFloat(lon) + 0.01 },
            { lat: parseFloat(lat) - 0.01, lng: parseFloat(lon) + 0.01 },
          ],
          center: { lat: parseFloat(lat), lng: parseFloat(lon) },
        },
      ],
      timestamp: Date.now(),
    };
    
    res.json(mockNdviData);
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

module.exports = router;

