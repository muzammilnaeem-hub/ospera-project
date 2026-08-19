const mongoose = require('mongoose');

const InvestmentOpportunitySchema = new mongoose.Schema({
  title: { type: String, required: true },
  sector: { type: String, required: true },
  amount: { type: String, required: true },
  dealId: { type: String, default: '' },
  roi: { type: String, default: 'N/A' },
  duration: { type: String, default: 'Flexible' },
  description: { type: String, default: '' },
  status: {
    type: String,
    enum: ['open', 'assigned', 'accepted', 'rejected', 'closed'],
    default: 'open',
  },
  investorId: { type: mongoose.Schema.Types.ObjectId, ref: 'User', default: null },
  assignedInvestorId: { type: mongoose.Schema.Types.ObjectId, ref: 'User', default: null },
  assignedAdmin: { type: String, default: '' },
  adminNotes: { type: String, default: '' },
  sourceRFQId: { type: mongoose.Schema.Types.ObjectId, ref: 'RFQ', default: null },
  createdAt: { type: Date, default: Date.now },
  updatedAt: { type: Date, default: Date.now },
});

module.exports = mongoose.model('InvestmentOpportunity', InvestmentOpportunitySchema);
