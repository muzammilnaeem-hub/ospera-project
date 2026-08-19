const express = require('express');
const router = express.Router();
const auth = require('../middleware/auth');
const User = require('../models/User');
const Chat = require('../models/Chat');

// Get all messages for a supplier (admin or supplier can access)
router.get('/messages/:supplierId', auth, async (req, res) => {
  try {
    const { supplierId } = req.params;
    const userId = req.user.id;
    const userRole = req.user.role;

    // Verify access - only the supplier or admin can view messages
    if (userRole !== 'admin' && userId !== supplierId) {
      return res.status(403).json({ msg: 'Not authorized to view these messages' });
    }

    const messages = await Chat.find({ supplierId })
      .sort({ timestamp: 1 })
      .limit(100)
      .exec();

    res.json(messages);
  } catch (error) {
    console.error('Error fetching messages:', error);
    res.status(500).json({ error: error.message });
  }
});

// Send a message
router.post('/send', auth, async (req, res) => {
  try {
    const { supplierId, message } = req.body;
    const userId = req.user.id;
    const userRole = req.user.role;
    const userName = req.user.businessName || req.user.email;

    if (!supplierId || !message) {
      return res.status(400).json({ msg: 'Supplier ID and message are required' });
    }

    // Verify that sender is either the supplier or an admin
    if (userRole !== 'admin' && userId !== supplierId) {
      return res.status(403).json({ msg: 'Not authorized to send messages for this supplier' });
    }

    const newMessage = new Chat({
      supplierId,
      adminId: userRole === 'admin' ? userId : null,
      senderRole: userRole,
      senderName: userName,
      message
    });

    await newMessage.save();
    res.status(201).json(newMessage);
  } catch (error) {
    console.error('Error sending message:', error);
    res.status(500).json({ error: error.message });
  }
});

// Mark messages as read
router.put('/mark-read/:supplierId', auth, async (req, res) => {
  try {
    const { supplierId } = req.params;
    const userId = req.user.id;
    const userRole = req.user.role;

    if (userRole !== 'admin') {
      return res.status(403).json({ msg: 'Only admin can mark messages as read' });
    }

    await Chat.updateMany(
      { supplierId, adminId: null },
      { read: true }
    );

    res.json({ msg: 'Messages marked as read' });
  } catch (error) {
    console.error('Error marking messages as read:', error);
    res.status(500).json({ error: error.message });
  }
});

module.exports = router;
