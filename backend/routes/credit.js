const express = require('express');
const router = express.Router();
const auth = require('../middleware/auth');
const User = require('../models/User');
const CreditTransaction = require('../models/CreditTransaction');

// ✅ REQUEST CREDIT (Users can request credit up to their limit)
router.post('/request', auth, async (req, res) => {
  try {
    const { amount, description } = req.body;

    if (!amount || amount <= 0) {
      return res.status(400).json({ msg: 'Valid amount is required' });
    }

    const user = await User.findById(req.user.id);
    if (!user) {
      return res.status(404).json({ msg: 'User not found' });
    }

    // Check if user has available credit
    const availableCredit = user.getAvailableCredit();
    if (amount > availableCredit) {
      return res.status(400).json({
        msg: 'Credit request exceeds available limit',
        availableCredit,
        requestedAmount: amount
      });
    }

    // Create credit request
    const transaction = new CreditTransaction({
      userId: user._id,
      amount,
      description: description || 'Credit request',
      status: 'pending'
    });

    await transaction.save();

    res.status(201).json({
      msg: 'Credit request submitted successfully',
      transaction
    });

  } catch (err) {
    console.error('Credit Request Error:', err);
    res.status(500).json({ msg: 'Server error', error: err.message });
  }
});

// ✅ GET USER'S CREDIT TRANSACTIONS
router.get('/my-transactions', auth, async (req, res) => {
  try {
    const transactions = await CreditTransaction.find({ userId: req.user.id })
      .sort({ createdAt: -1 });

    res.json(transactions);
  } catch (err) {
    console.error('Get Transactions Error:', err);
    res.status(500).json({ msg: 'Server error', error: err.message });
  }
});

// ✅ REPAY CREDIT (Users can repay approved credit)
router.post('/repay/:id', auth, async (req, res) => {
  try {
    const transaction = await CreditTransaction.findById(req.params.id);
    if (!transaction) {
      return res.status(404).json({ msg: 'Transaction not found' });
    }

    if (transaction.userId.toString() !== req.user.id) {
      return res.status(403).json({ msg: 'Access denied' });
    }

    if (transaction.status !== 'approved') {
      return res.status(400).json({ msg: 'Can only repay approved transactions' });
    }

    // Update transaction status to repaid
    transaction.status = 'repaid';
    transaction.repaidAt = new Date();
    await transaction.save();

    // Update user's used credit
    const user = await User.findById(req.user.id);
    await user.updateCreditUsage(-transaction.amount);

    res.json({
      msg: 'Credit repaid successfully',
      transaction
    });

  } catch (err) {
    console.error('Repay Credit Error:', err);
    res.status(500).json({ msg: 'Server error', error: err.message });
  }
});

// ✅ GET USER'S CREDIT STATUS
router.get('/status', auth, async (req, res) => {
  try {
    const user = await User.findById(req.user.id);
    if (!user) {
      return res.status(404).json({ msg: 'User not found' });
    }

    const totalUsed = await CreditTransaction.getTotalCreditUsed(user._id);
    const pendingRequests = await CreditTransaction.getPendingRequests(user._id);

    res.json({
      tier: user.tier,
      creditLimit: user.creditLimit,
      usedCredit: totalUsed,
      availableCredit: user.creditLimit - totalUsed,
      pendingRequests: pendingRequests.length,
      pendingAmount: pendingRequests.reduce((sum, req) => sum + req.amount, 0)
    });

  } catch (err) {
    console.error('Credit Status Error:', err);
    res.status(500).json({ msg: 'Server error', error: err.message });
  }
});

// ✅ ADMIN: GET ALL PENDING CREDIT REQUESTS
router.get('/pending', auth, async (req, res) => {
  try {
    if (req.user.role !== 'admin') {
      return res.status(403).json({ msg: 'Admin access required' });
    }

    const requests = await CreditTransaction.find({ status: 'pending' })
      .populate('userId', 'email businessName tier creditLimit')
      .sort({ createdAt: -1 });

    res.json(requests);
  } catch (err) {
    console.error('Get Pending Requests Error:', err);
    res.status(500).json({ msg: 'Server error', error: err.message });
  }
});

// ✅ ADMIN: APPROVE CREDIT REQUEST
router.post('/approve/:id', auth, async (req, res) => {
  try {
    if (req.user.role !== 'admin') {
      return res.status(403).json({ msg: 'Admin access required' });
    }

    const { dueDate } = req.body;
    if (!dueDate) {
      return res.status(400).json({ msg: 'Due date is required for approval' });
    }

    const transaction = await CreditTransaction.findById(req.params.id);
    if (!transaction) {
      return res.status(404).json({ msg: 'Transaction not found' });
    }

    if (transaction.status !== 'pending') {
      return res.status(400).json({ msg: 'Transaction is not pending' });
    }

    // Check user's available credit
    const user = await User.findById(transaction.userId);
    const availableCredit = user.getAvailableCredit();

    if (transaction.amount > availableCredit) {
      return res.status(400).json({
        msg: 'Cannot approve: exceeds user\'s available credit',
        availableCredit,
        requestedAmount: transaction.amount
      });
    }

    // Update transaction
    transaction.status = 'approved';
    transaction.dueDate = new Date(dueDate);
    transaction.approvedBy = req.user.id;

    await transaction.save();

    // Update user's used credit
    await user.updateCreditUsage(transaction.amount);

    res.json({
      msg: 'Credit request approved successfully',
      transaction
    });

  } catch (err) {
    console.error('Approve Credit Error:', err);
    res.status(500).json({ msg: 'Server error', error: err.message });
  }
});

// ✅ ADMIN: REJECT CREDIT REQUEST
router.post('/reject/:id', auth, async (req, res) => {
  try {
    if (req.user.role !== 'admin') {
      return res.status(403).json({ msg: 'Admin access required' });
    }

    const transaction = await CreditTransaction.findById(req.params.id);
    if (!transaction) {
      return res.status(404).json({ msg: 'Transaction not found' });
    }

    if (transaction.status !== 'pending') {
      return res.status(400).json({ msg: 'Transaction is not pending' });
    }

    transaction.status = 'rejected';
    await transaction.save();

    res.json({
      msg: 'Credit request rejected',
      transaction
    });

  } catch (err) {
    console.error('Reject Credit Error:', err);
    res.status(500).json({ msg: 'Server error', error: err.message });
  }
});

// ✅ MAKE PAYMENT (Mark transaction as paid)
router.post('/pay/:id', auth, async (req, res) => {
  try {
    const transaction = await CreditTransaction.findById(req.params.id);
    if (!transaction) {
      return res.status(404).json({ msg: 'Transaction not found' });
    }

    // Check ownership or admin access
    if (transaction.userId.toString() !== req.user.id && req.user.role !== 'admin') {
      return res.status(403).json({ msg: 'Access denied' });
    }

    if (transaction.status !== 'approved') {
      return res.status(400).json({ msg: 'Only approved transactions can be paid' });
    }

    transaction.status = 'paid';
    await transaction.save();

    // Update user's used credit (reduce by paid amount)
    const user = await User.findById(transaction.userId);
    await user.updateCreditUsage(-transaction.amount);

    res.json({
      msg: 'Payment processed successfully',
      transaction
    });

  } catch (err) {
    console.error('Payment Error:', err);
    res.status(500).json({ msg: 'Server error', error: err.message });
  }
});

// ✅ ADMIN: GET OVERDUE PAYMENTS
router.get('/admin/overdue', auth, async (req, res) => {
  try {
    if (req.user.role !== 'admin') {
      return res.status(403).json({ msg: 'Admin access required' });
    }

    const overdue = await CreditTransaction.getOverduePayments();
    res.json(overdue);
  } catch (err) {
    console.error('Get Overdue Error:', err);
    res.status(500).json({ msg: 'Server error', error: err.message });
  }
});

// ✅ ADMIN: UPDATE USER TIER
router.put('/admin/user/:id/tier', auth, async (req, res) => {
  try {
    if (req.user.role !== 'admin') {
      return res.status(403).json({ msg: 'Admin access required' });
    }

    const { tier } = req.body;
    const validTiers = ['Bronze', 'Silver', 'Gold', 'Platinum'];

    if (!validTiers.includes(tier)) {
      return res.status(400).json({ msg: 'Invalid tier' });
    }

    const user = await User.findById(req.params.id);
    if (!user) {
      return res.status(404).json({ msg: 'User not found' });
    }

    // Check if user has outstanding credit that exceeds new limit
    const totalUsed = await CreditTransaction.getTotalCreditUsed(user._id);
    const newLimit = {
      'Bronze': 50000,
      'Silver': 100000,
      'Gold': 250000,
      'Platinum': 500000
    }[tier];

    if (totalUsed > newLimit) {
      return res.status(400).json({
        msg: 'Cannot downgrade tier: user has credit usage exceeding new limit',
        currentUsage: totalUsed,
        newLimit
      });
    }

    user.tier = tier;
    user.creditLimit = newLimit;
    user.updatedAt = new Date();
    await user.save();

    res.json({
      msg: 'User tier updated successfully',
      user: {
        id: user._id,
        tier: user.tier,
        creditLimit: user.creditLimit,
        usedCredit: totalUsed,
        availableCredit: newLimit - totalUsed
      }
    });

  } catch (err) {
    console.error('Update Tier Error:', err);
    res.status(500).json({ msg: 'Server error', error: err.message });
  }
});

module.exports = router;