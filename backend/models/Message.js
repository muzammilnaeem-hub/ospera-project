const mongoose = require('mongoose');

const MessageSchema = new mongoose.Schema({
  senderId: {
    type: mongoose.Schema.Types.ObjectId,
    ref: 'User',
    required: true
  },
  senderRole: {
    type: String,
    enum: ['supplier', 'consumer', 'investor', 'admin'],
    required: true
  },
  senderName: {
    type: String,
    required: true
  },
  senderEmail: {
    type: String,
    required: true
  },
  subject: {
    type: String,
    default: ''
  },
  message: {
    type: String,
    required: true
  },
  replies: [{
    adminId: mongoose.Schema.Types.ObjectId,
    adminName: String,
    adminEmail: String,
    replyMessage: String,
    replyDate: Date
  }],
  read: {
    type: Boolean,
    default: false
  },
  status: {
    type: String,
    enum: ['open', 'replied', 'closed'],
    default: 'open'
  },
  timestamp: {
    type: Date,
    default: Date.now
  },
  createdAt: {
    type: Date,
    default: Date.now,
    expire: 7776000 // Auto-delete after 90 days
  }
});

// Index for efficient querying
MessageSchema.index({ senderId: 1, timestamp: -1 });
MessageSchema.index({ senderRole: 1, timestamp: -1 });
MessageSchema.index({ read: 1, timestamp: -1 });

module.exports = mongoose.model('Message', MessageSchema);
