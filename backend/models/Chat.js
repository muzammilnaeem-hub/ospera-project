const mongoose = require('mongoose');

const ChatSchema = new mongoose.Schema({
  supplierId: {
    type: mongoose.Schema.Types.ObjectId,
    ref: 'User',
    required: true
  },
  adminId: {
    type: mongoose.Schema.Types.ObjectId,
    ref: 'User',
    default: null
  },
  senderRole: {
    type: String,
    enum: ['supplier', 'admin'],
    required: true
  },
  senderName: {
    type: String,
    required: true
  },
  message: {
    type: String,
    required: true
  },
  read: {
    type: Boolean,
    default: false
  },
  timestamp: {
    type: Date,
    default: Date.now
  },
  createdAt: {
    type: Date,
    default: Date.now,
    expire: 2592000 // Auto-delete after 30 days
  }
});

// Index for efficient querying
ChatSchema.index({ supplierId: 1, timestamp: -1 });
ChatSchema.index({ adminId: 1, timestamp: -1 });

module.exports = mongoose.model('Chat', ChatSchema);
