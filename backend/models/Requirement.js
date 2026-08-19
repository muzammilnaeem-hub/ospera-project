const mongoose = require('mongoose');

const RequirementSchema = new mongoose.Schema({
  consumerId: { type: mongoose.Schema.Types.ObjectId, ref: 'Consumer', required: true },
  items: [
    {
      productName: { type: String, required: true },
      productId: { type: mongoose.Schema.Types.ObjectId, ref: 'Product' },
      supplierId: { type: mongoose.Schema.Types.ObjectId, ref: 'Supplier' },
      quantity: { type: Number, required: true },
      deliveryType: { type: String, enum: ['urgent', 'date'], required: true },
      deliveryDate: { type: Date },
      paymentType: { type: String, enum: ['cash', 'credit'], required: true },
      creditDays: { type: Number, enum: [15, 30] },
      isCustom: { type: Boolean, default: false },
    },
  ],
  status: { type: String, enum: ['pending', 'accepted', 'rejected'], default: 'pending' },
  createdAt: { type: Date, default: Date.now },
});

module.exports = mongoose.model('Requirement', RequirementSchema);