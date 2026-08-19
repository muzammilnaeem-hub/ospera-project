const express = require('express');
const router = express.Router();
const auth = require('../middleware/auth');
const RFQ = require('../models/RFQ');
const Notification = require('../models/Notification');
const User = require('../models/User');
const InvestmentOpportunity = require('../models/InvestmentOpportunity');

const normalizeUser = (user) => ({
  id: user?._id?.toString(),
  email: user?.email || '',
  role: user?.role || '',
  businessName: user?.businessName || user?.fullName || user?.email || '',
});

const emitEvent = (req, event, payload) => {
  const io = req.app.get('io');
  if (io) {
    io.emit(event, payload);
  }
};

const emitToRole = (req, role, event, payload) => {
  const io = req.app.get('io');
  if (io) {
    io.to(role).emit(event, payload);
  }
};

const emitToUser = (req, userId, event, payload) => {
  const io = req.app.get('io');
  if (io) {
    io.to(`user:${userId}`).emit(event, payload);
  }
};

const createNotification = async ({ userId, role, title, message, type, referenceId }) => {
  if (!userId) return null;
  return Notification.create({ userId, role, title, message, type, referenceId });
};

router.post('/', auth, async (req, res) => {
  try {
    const currentUser = await User.findById(req.user.id);
    if (!currentUser || currentUser.role !== 'consumer') {
      return res.status(403).json({ msg: 'Only consumers can create RFQs.' });
    }

    const { productName, category, quantity, unit, budget, description, deadline, paymentType, creditDays } = req.body;
    if (!productName || !quantity) {
      return res.status(400).json({ msg: 'productName and quantity are required.' });
    }

    const normalizedPaymentType = paymentType === 'credit' ? 'credit' : 'cash';
    const normalizedCreditDays = normalizedPaymentType === 'credit' ? (creditDays || '30') : '';

    const rfq = await RFQ.create({
      consumerId: currentUser._id,
      consumerName: currentUser.businessName || currentUser.fullName || currentUser.email,
      consumerEmail: currentUser.email,
      productName,
      category: category || '',
      quantity,
      unit: unit || '',
      budget: budget || '',
      description: description || '',
      deadline: deadline || '',
      paymentType: normalizedPaymentType,
      creditDays: normalizedCreditDays,
      status: 'pending',
    });

    await createNotification({
      userId: currentUser._id,
      role: 'consumer',
      title: 'RFQ submitted',
      message: `Your RFQ for ${productName} was sent to suppliers.`,
      type: 'rfq_created',
      referenceId: rfq._id.toString(),
    });

    emitEvent(req, 'rfq_created', { rfq, consumer: normalizeUser(currentUser) });
    emitToRole(req, 'supplier', 'rfq_created', { rfq, consumer: normalizeUser(currentUser) });
    emitToRole(req, 'admin', 'rfq_created', { rfq, consumer: normalizeUser(currentUser) });

    res.status(201).json({ msg: 'RFQ submitted successfully', rfq });
  } catch (error) {
    console.error('Create RFQ error:', error);
    res.status(500).json({ msg: 'Server error', error: error.message });
  }
});

router.get('/consumer', auth, async (req, res) => {
  try {
    const rfqs = await RFQ.find({ consumerId: req.user.id }).sort({ createdAt: -1 });
    res.json(rfqs);
  } catch (error) {
    res.status(500).json({ msg: 'Server error', error: error.message });
  }
});

router.get('/supplier', auth, async (req, res) => {
  try {
    const rfqs = await RFQ.find({ status: { $in: ['pending', 'accepted', 'rejected'] } }).sort({ createdAt: -1 });
    res.json(rfqs);
  } catch (error) {
    res.status(500).json({ msg: 'Server error', error: error.message });
  }
});

router.get('/admin', auth, async (req, res) => {
  try {
    const currentUser = await User.findById(req.user.id);
    if (!currentUser || currentUser.role !== 'admin') {
      return res.status(403).json({ msg: 'Admin access required.' });
    }

    const rfqs = await RFQ.find({}).sort({ createdAt: -1 });
    res.json(rfqs);
  } catch (error) {
    res.status(500).json({ msg: 'Server error', error: error.message });
  }
});

router.post('/:id/respond', auth, async (req, res) => {
  try {
    const currentUser = await User.findById(req.user.id);
    if (!currentUser || currentUser.role !== 'supplier') {
      return res.status(403).json({ msg: 'Only suppliers can respond to RFQs.' });
    }

    const { status, quotation } = req.body;
    if (!['accepted', 'rejected'].includes(status)) {
      return res.status(400).json({ msg: 'status must be accepted or rejected.' });
    }

    const rfq = await RFQ.findById(req.params.id);
    if (!rfq) return res.status(404).json({ msg: 'RFQ not found.' });

    rfq.supplierResponse = {
      supplierId: currentUser._id,
      supplierName: currentUser.businessName || currentUser.fullName || currentUser.email,
      status,
      quotation: quotation || '',
      respondedAt: new Date(),
    };
    rfq.status = status;
    rfq.updatedAt = new Date();
    await rfq.save();

    const adminUser = await User.findOne({ role: 'admin' });
    if (adminUser) {
      await createNotification({
        userId: adminUser._id,
        role: 'admin',
        title: `RFQ ${status}`,
        message: `${currentUser.businessName || currentUser.email} ${status} RFQ for ${rfq.productName}.`,
        type: 'rfq_supplier_response',
        referenceId: rfq._id.toString(),
      });
    }

    emitEvent(req, 'rfq_status_changed', { rfq, supplier: normalizeUser(currentUser) });
    emitToRole(req, 'consumer', 'rfq_status_changed', { rfq, supplier: normalizeUser(currentUser) });
    emitToRole(req, 'admin', 'rfq_status_changed', { rfq, supplier: normalizeUser(currentUser) });

    res.json({ msg: `RFQ ${status} successfully`, rfq });
  } catch (error) {
    console.error('RFQ respond error:', error);
    res.status(500).json({ msg: 'Server error', error: error.message });
  }
});

router.post('/:id/assign-investors', auth, async (req, res) => {
  try {
    const currentUser = await User.findById(req.user.id);
    if (!currentUser || currentUser.role !== 'admin') {
      return res.status(403).json({ msg: 'Admin access required.' });
    }

    const { investorIds = [], dealId = '', investmentAmount = '' } = req.body;
    if (!investorIds.length) {
      return res.status(400).json({ msg: 'At least one investor id is required.' });
    }

    const rfq = await RFQ.findById(req.params.id);
    if (!rfq) return res.status(404).json({ msg: 'RFQ not found.' });

    rfq.assignedInvestorIds = investorIds;
    rfq.status = 'assigned_to_investors';
    rfq.updatedAt = new Date();
    await rfq.save();

    const createdOpportunities = [];
    for (const investorId of investorIds) {
      const opportunity = await InvestmentOpportunity.create({
        title: `Investment request: ${rfq.productName}`,
        sector: rfq.category || 'General',
        amount: investmentAmount || rfq.budget || 'TBD',
        dealId: dealId || `DEAL-${Date.now().toString().slice(-4)}`,
        roi: 'Negotiable',
        duration: rfq.deadline || 'Flexible',
        description: `${rfq.description || 'Admin assigned investment opportunity from rejected RFQ.'}`,
        status: 'assigned',
        assignedInvestorId: investorId,
        assignedAdmin: currentUser.businessName || currentUser.fullName || currentUser.email,
        sourceRFQId: rfq._id,
      });
      createdOpportunities.push(opportunity);
    }

    for (const investorId of investorIds) {
      const investor = await User.findById(investorId);
      if (investor) {
        await createNotification({
          userId: investor._id,
          role: 'investor',
          title: 'New investment opportunity',
          message: `Admin assigned a new investment request for ${rfq.productName}.`,
          type: 'investment_assigned',
          referenceId: rfq._id.toString(),
        });
      }
    }

    emitEvent(req, 'investment_assigned', { rfq, opportunities: createdOpportunities, investorIds });
    emitToRole(req, 'investor', 'investment_assigned', { rfq, opportunities: createdOpportunities, investorIds });
    emitToRole(req, 'admin', 'investment_assigned', { rfq, opportunities: createdOpportunities, investorIds });

    res.json({ msg: 'Investment opportunities assigned', rfq, opportunities: createdOpportunities });
  } catch (error) {
    console.error('Assign investors error:', error);
    res.status(500).json({ msg: 'Server error', error: error.message });
  }
});

router.get('/notifications', auth, async (req, res) => {
  try {
    const notifications = await Notification.find({ userId: req.user.id }).sort({ createdAt: -1 }).limit(20);
    res.json(notifications);
  } catch (error) {
    res.status(500).json({ msg: 'Server error', error: error.message });
  }
});

module.exports = router;
