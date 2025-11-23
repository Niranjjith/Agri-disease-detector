const express = require('express');
const router = express.Router();
const axios = require('axios');

// Get weather data
router.get('/:lat/:lon', async (req, res) => {
  try {
    const { lat, lon } = req.params;
    const apiKey = process.env.WEATHER_API_KEY;
    
    const response = await axios.get(
      `https://api.openweathermap.org/data/2.5/weather?lat=${lat}&lon=${lon}&appid=${apiKey}&units=metric`
    );
    
    res.json(response.data);
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

// Calculate disease risk based on weather
router.post('/disease-risk', async (req, res) => {
  try {
    const { latitude, longitude, weather } = req.body;
    
    // Calculate risk based on weather conditions
    let risk = 0.0;
    
    if (weather.humidity > 70) risk += 0.3;
    if (weather.temp < 20 || weather.temp > 30) risk += 0.2;
    if (weather.rainfall > 10) risk += 0.2;
    if (weather.wind_speed > 15) risk += 0.1;
    
    // High humidity + moderate temp = ideal for fungal diseases
    if (weather.humidity > 70 && weather.temp >= 20 && weather.temp <= 28) {
      risk += 0.2;
    }
    
    risk = Math.min(risk, 1.0);
    
    const recommendations = [];
    if (risk > 0.7) {
      recommendations.push('High disease risk detected. Consider preventive measures.');
    }
    if (weather.humidity > 70) {
      recommendations.push('High humidity detected. Ensure proper ventilation.');
    }
    
    res.json({
      risk,
      recommendations,
      timestamp: new Date().toISOString(),
    });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

module.exports = router;

