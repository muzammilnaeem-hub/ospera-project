const mongoose = require('mongoose');

const RFQSchema = new mongoose.Schema({
  consumerId: { type: mongoose.Schema.Types.ObjectId, ref: 'User', required: true },
  consumerName: { type: String, default: '' },
  consumerEmail: { type: String, default: '' },
  productName: { type: String, required: true },
  category: { type: String, default: '' },
  quantity: { type: String, default: '' },
  unit: { type: String, default: '' },
  budget: { type: String, default: '' },
  description: { type: String, default: '' },
  deadline: { type: String, default: '' },
  paymentType: { type: String, enum: ['cash', 'credit'], default: 'cash' },
  creditDays: { type: String, default: '' },
  status: {
    type: String,
    enum: ['pending', 'accepted', 'rejected', 'assigned_to_investors', 'investor_accepted', 'investor_rejected'],
    default: 'pending',
  },
  supplierResponse: {
    supplierId: { type: mongoose.Schema.Types.ObjectId, ref: 'User', default: null },
    supplierName: { type: String, default: '' },
    status: { type: String, enum: ['accepted', 'rejected', 'pending'], default: 'pending' },
    quotation: { type: String, default: '' },
    respondedAt: { type: Date, default: null },
  },
  assignedInvestorIds: [{ type: mongoose.Schema.Types.ObjectId, ref: 'User', default: [] }],
  createdAt: { type: Date, default: Date.now },
  updatedAt: { type: Date, default: Date.now },
});

module.exports = mongoose.model('RFQ', RFQSchema);
