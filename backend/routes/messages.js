const express = require('express');
const router = express.Router();
const auth = require('../middleware/auth');
const User = require('../models/User');
const Message = require('../models/Message');

// ✅ Send message to admin (stakeholder route)
router.post('/send-to-admin', auth, async (req, res) => {
  try {
    const { subject, message } = req.body;
    const userId = req.user.id;
    const userRole = req.user.role;
    const userName = req.user.businessName || req.user.email;
    const userEmail = req.user.email;

    if (!message) {
      return res.status(400).json({ msg: 'Message is required' });
    }

    // Only stakeholders can send messages to admin, not admin
    if (userRole === 'admin') {
      return res.status(403).json({ msg: 'Admins cannot send messages to themselves' });
    }

    const newMessage = new Message({
      senderId: userId,
      senderRole: userRole,
      senderName: userName,
      senderEmail: userEmail,
      subject: subject || `Message from ${userRole}`,
      message,
      status: 'open'
    });

    await newMessage.save();

    res.status(201).json({
      msg: 'Message sent to admin successfully',
      message: newMessage
    });
  } catch (error) {
    console.error('Error sending message to admin:', error);
    res.status(500).json({ error: error.message });
  }
});

// ✅ Get all messages for admin (admin only)
router.get('/admin/inbox', auth, async (req, res) => {
  try {
    if (req.user.role !== 'admin') {
      return res.status(403).json({ msg: 'Only admins can view all messages' });
    }

    const messages = await Message.find()
      .sort({ timestamp: -1 })
      .exec();

    // Count unread messages
    const unreadCount = await Message.countDocuments({ read: false });

    res.json({
      messages,
      unreadCount
    });
  } catch (error) {
    console.error('Error fetching admin inbox:', error);
    res.status(500).json({ error: error.message });
  }
});

// ✅ Get specific message thread with replies
router.get('/admin/message/:messageId', auth, async (req, res) => {
  try {
    if (req.user.role !== 'admin') {
      return res.status(403).json({ msg: 'Only admins can view messages' });
    }

    const message = await Message.findById(req.params.messageId);

    if (!message) {
      return res.status(404).json({ msg: 'Message not found' });
    }

    // Mark as read
    if (!message.read) {
      message.read = true;
      await message.save();
    }

    res.json(message);
  } catch (error) {
    console.error('Error fetching message:', error);
    res.status(500).json({ error: error.message });
  }
});

// ✅ Reply to message (admin only)
router.post('/admin/reply/:messageId', auth, async (req, res) => {
  try {
    if (req.user.role !== 'admin') {
      return res.status(403).json({ msg: 'Only admins can reply to messages' });
    }

    const { replyMessage } = req.body;
    const messageId = req.params.messageId;

    if (!replyMessage) {
      return res.status(400).json({ msg: 'Reply message is required' });
    }

    const message = await Message.findById(messageId);

    if (!message) {
      return res.status(404).json({ msg: 'Message not found' });
    }

    // Add reply
    message.replies.push({
      adminId: req.user.id,
      adminName: req.user.businessName || 'Admin',
      adminEmail: req.user.email,
      replyMessage,
      replyDate: new Date()
    });

    // Update status
    message.status = 'replied';

    await message.save();

    res.json({
      msg: 'Reply sent successfully',
      message
    });
  } catch (error) {
    console.error('Error replying to message:', error);
    res.status(500).json({ error: error.message });
  }
});

// ✅ Get unread message count for admin
router.get('/admin/unread-count', auth, async (req, res) => {
  try {
    if (req.user.role !== 'admin') {
      return res.status(403).json({ msg: 'Only admins can check message count' });
    }

    const unreadCount = await Message.countDocuments({ read: false });

    res.json({ unreadCount });
  } catch (error) {
    console.error('Error getting unread count:', error);
    res.status(500).json({ error: error.message });
  }
});

// ✅ Get stakeholder's own sent messages
router.get('/my-messages', auth, async (req, res) => {
  try {
    const userId = req.user.id;

    const messages = await Message.find({ senderId: userId })
      .sort({ timestamp: -1 })
      .exec();

    res.json(messages);
  } catch (error) {
    console.error('Error fetching user messages:', error);
    res.status(500).json({ error: error.message });
  }
});

// ✅ Mark message as read
router.put('/mark-read/:messageId', auth, async (req, res) => {
  try {
    const message = await Message.findByIdAndUpdate(
      req.params.messageId,
      { read: true },
      { new: true }
    );

    if (!message) {
      return res.status(404).json({ msg: 'Message not found' });
    }

    res.json({ msg: 'Message marked as read', message });
  } catch (error) {
    console.error('Error marking message as read:', error);
    res.status(500).json({ error: error.message });
  }
});

module.exports = router;
