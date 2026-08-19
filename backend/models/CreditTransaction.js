const mongoose = require('mongoose');

const CreditTransactionSchema = new mongoose.Schema({
  userId: {
    type: mongoose.Schema.Types.ObjectId,
    ref: 'User',
    required: true
  },
  amount: {
    type: Number,
    required: true,
    min: 0
  },
  status: {
    type: String,
    enum: ['pending', 'approved', 'rejected', 'paid'],
    default: 'pending',
    required: true
  },
  dueDate: {
    type: Date,
    required: function() {
      return this.status === 'approved';
    }
  },
  description: {
    type: String,
    trim: true
  },
  approvedBy: {
    type: mongoose.Schema.Types.ObjectId,
    ref: 'User'
  },
  approvedAt: Date,
  paidAt: Date,
  createdAt: {
    type: Date,
    default: Date.now
  },
  updatedAt: {
    type: Date,
    default: Date.now
  }
});

// Index for efficient querying
CreditTransactionSchema.index({ userId: 1, createdAt: -1 });
CreditTransactionSchema.index({ status: 1, dueDate: 1 });
CreditTransactionSchema.index({ userId: 1, status: 1 });

// Pre-save middleware to update timestamps
CreditTransactionSchema.pre('save', function(next) {
  this.updatedAt = new Date();

  // Set approved timestamp when status changes to approved
  if (this.isModified('status') && this.status === 'approved' && !this.approvedAt) {
    this.approvedAt = new Date();
  }

  // Set paid timestamp when status changes to paid
  if (this.isModified('status') && this.status === 'paid' && !this.paidAt) {
    this.paidAt = new Date();
  }

  // Validate due date for approved transactions
  if (this.status === 'approved' && this.dueDate && this.dueDate <= new Date()) {
    const error = new Error('Due date must be in the future for approved transactions');
    return next(error);
  }

  next();
});

// Static method to get total credit used by user
CreditTransactionSchema.statics.getTotalCreditUsed = async function(userId) {
  const result = await this.aggregate([
    { $match: { userId: mongoose.Types.ObjectId(userId), status: 'approved' } },
    { $group: { _id: null, total: { $sum: '$amount' } } }
  ]);
  return result.length > 0 ? result[0].total : 0;
};

// Static method to get pending credit requests
CreditTransactionSchema.statics.getPendingRequests = function(userId) {
  return this.find({ userId, status: 'pending' }).sort({ createdAt: -1 });
};

// Static method to get overdue payments
CreditTransactionSchema.statics.getOverduePayments = function() {
  return this.find({
    status: 'approved',
    dueDate: { $lt: new Date() }
  }).populate('userId', 'email businessName tier');
};

// Instance method to check if payment is overdue
CreditTransactionSchema.methods.isOverdue = function() {
  return this.status === 'approved' && this.dueDate && this.dueDate < new Date();
};

// Instance method to calculate days overdue
CreditTransactionSchema.methods.daysOverdue = function() {
  if (!this.isOverdue()) return 0;
  const now = new Date();
  const diffTime = now - this.dueDate;
  return Math.ceil(diffTime / (1000 * 60 * 60 * 24));
};

module.exports = mongoose.model('CreditTransaction', CreditTransactionSchema);