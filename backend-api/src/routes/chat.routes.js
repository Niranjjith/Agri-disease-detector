const express = require('express');
const router = express.Router();

// Get chat messages
router.get('/:conversationId', async (req, res) => {
  try {
    const { conversationId } = req.params;
    
    // Mock messages - in production, fetch from database
    const mockMessages = [];
    
    res.json(mockMessages);
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

// Send chat message
router.post('/send', async (req, res) => {
  try {
    const message = req.body;
    
    // Save to database
    // const saved = await ChatMessage.create(message);
    
    // Emit via WebSocket for real-time delivery
    const { io } = require('../server');
    io.to(`chat-${message.conversation_id}`).emit('new-message', message);
    
    res.json({ success: true, message });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

module.exports = router;

