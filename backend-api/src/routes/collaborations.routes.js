const express = require('express');
const router = express.Router();

// Get collaborators for a farm
router.get('/:farmId', async (req, res) => {
  try {
    const { farmId } = req.params;
    
    // Mock collaborators - in production, fetch from database
    const mockCollaborators = [
      {
        id: 'user_1',
        name: 'John Farmer',
        role: 'Owner',
        email: 'john@example.com',
      },
      {
        id: 'user_2',
        name: 'Jane Agronomist',
        role: 'Expert',
        email: 'jane@example.com',
      },
    ];
    
    res.json(mockCollaborators);
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

// Share alert with collaborators
router.post('/share', async (req, res) => {
  try {
    const alert = req.body;
    
    // Emit to all collaborators via WebSocket
    const { io } = require('../server');
    io.to(`farm-${alert.farmId || 'default'}`).emit('shared-alert', alert);
    
    res.json({ success: true, alert });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

module.exports = router;

