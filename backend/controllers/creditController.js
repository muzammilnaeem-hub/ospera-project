const User = require('../models/User');
const CreditTransaction = require('../models/CreditTransaction');

// ✅ REQUEST CREDIT
const requestCredit = async (req, res) => {
  try {
    const { amount } = req.body;
    const userId = req.user.id;

    // Validate amount
    if (!amount || amount <= 0) {
      return res.status(400).json({ msg: 'Please provide a valid amount greater than 0' });
    }

    // Get user
    const user = await User.findById(userId);
    if (!user) {
      return res.status(404).json({ msg: 'User not found' });
    }

    // Check if user is approved
    if (user.status !== 'approved') {
      return res.status(403).json({ msg: 'Account must be approved to request credit' });
    }

    // Check credit limit
    const availableCredit = user.creditLimit - user.usedCredit;
    if (availableCredit < amount) {
      return res.status(400).json({
        msg: 'Insufficient credit limit',
        availableCredit,
        requestedAmount: amount,
        creditLimit: user.creditLimit,
        usedCredit: user.usedCredit
      });
    }

    // Create transaction
    const transaction = new CreditTransaction({
      userId: userId,
      amount: amount,
      status: 'pending',
      description: `Credit request for ${amount}`
    });

    await transaction.save();

    res.status(201).json({
      msg: 'Credit request submitted successfully',
      transaction: {
        id: transaction._id,
        amount: transaction.amount,
        status: transaction.status,
        createdAt: transaction.createdAt
      }
    });

  } catch (err) {
    console.error('Request Credit Error:', err);
    res.status(500).json({ msg: 'Server error', error: err.message });
  }
};

// ✅ APPROVE CREDIT (Admin only)
const approveCredit = async (req, res) => {
  try {
    const { id } = req.params;
    const adminId = req.user.id;

    // Find transaction
    const transaction = await CreditTransaction.findById(id);
    if (!transaction) {
      return res.status(404).json({ msg: 'Transaction not found' });
    }

    // Check if already processed
    if (transaction.status !== 'pending') {
      return res.status(400).json({ msg: 'Transaction already processed' });
    }

    // Get user
    const user = await User.findById(transaction.userId);
    if (!user) {
      return res.status(404).json({ msg: 'User not found' });
    }

    // Check available credit again (in case it changed)
    const availableCredit = user.creditLimit - user.usedCredit;
    if (availableCredit < transaction.amount) {
      return res.status(400).json({
        msg: 'Insufficient credit limit - user may have used credit since request',
        availableCredit,
        requestedAmount: transaction.amount
      });
    }

    // Update transaction
    transaction.status = 'approved';
    transaction.approvedBy = adminId;
    transaction.approvedAt = new Date();
    transaction.dueDate = new Date(Date.now() + 30 * 24 * 60 * 60 * 1000); // 30 days
    transaction.updatedAt = new Date();

    // Update user's used credit
    user.usedCredit += transaction.amount;
    user.updatedAt = new Date();

    await transaction.save();
    await user.save();

    res.json({
      msg: 'Credit approved successfully',
      transaction: {
        id: transaction._id,
        amount: transaction.amount,
        status: transaction.status,
        dueDate: transaction.dueDate,
        approvedAt: transaction.approvedAt
      },
      user: {
        usedCredit: user.usedCredit,
        availableCredit: user.creditLimit - user.usedCredit
      }
    });

  } catch (err) {
    console.error('Approve Credit Error:', err);
    res.status(500).json({ msg: 'Server error', error: err.message });
  }
};

// ✅ REJECT CREDIT (Admin only)
const rejectCredit = async (req, res) => {
  try {
    const { id } = req.params;
    const adminId = req.user.id;

    // Find transaction
    const transaction = await CreditTransaction.findById(id);
    if (!transaction) {
      return res.status(404).json({ msg: 'Transaction not found' });
    }

    // Check if already processed
    if (transaction.status !== 'pending') {
      return res.status(400).json({ msg: 'Transaction already processed' });
    }

    // Update transaction
    transaction.status = 'rejected';
    transaction.approvedBy = adminId;
    transaction.updatedAt = new Date();

    await transaction.save();

    res.json({
      msg: 'Credit request rejected',
      transaction: {
        id: transaction._id,
        amount: transaction.amount,
        status: transaction.status,
        updatedAt: transaction.updatedAt
      }
    });

  } catch (err) {
    console.error('Reject Credit Error:', err);
    res.status(500).json({ msg: 'Server error', error: err.message });
  }
};

// ✅ REPAY CREDIT
const repayCredit = async (req, res) => {
  try {
    const { id } = req.params;
    const userId = req.user.id;

    // Find transaction
    const transaction = await CreditTransaction.findById(id);
    if (!transaction) {
      return res.status(404).json({ msg: 'Transaction not found' });
    }

    // Check ownership
    if (transaction.userId.toString() !== userId) {
      return res.status(403).json({ msg: 'Access denied - not your transaction' });
    }

    // Check if approved
    if (transaction.status !== 'approved') {
      return res.status(400).json({ msg: 'Only approved transactions can be repaid' });
    }

    // Get user
    const user = await User.findById(userId);
    if (!user) {
      return res.status(404).json({ msg: 'User not found' });
    }

    // Check if user has enough used credit
    if (user.usedCredit < transaction.amount) {
      return res.status(400).json({
        msg: 'Used credit mismatch',
        usedCredit: user.usedCredit,
        transactionAmount: transaction.amount
      });
    }

    // Update transaction
    transaction.status = 'paid';
    transaction.paidAt = new Date();
    transaction.updatedAt = new Date();

    // Update user's used credit
    user.usedCredit -= transaction.amount;
    user.updatedAt = new Date();

    await transaction.save();
    await user.save();

    res.json({
      msg: 'Credit repaid successfully',
      transaction: {
        id: transaction._id,
        amount: transaction.amount,
        status: transaction.status,
        paidAt: transaction.paidAt
      },
      user: {
        usedCredit: user.usedCredit,
        availableCredit: user.creditLimit - user.usedCredit
      }
    });

  } catch (err) {
    console.error('Repay Credit Error:', err);
    res.status(500).json({ msg: 'Server error', error: err.message });
  }
};

// ✅ GET USER TRANSACTIONS
const getUserTransactions = async (req, res) => {
  try {
    const userId = req.user.id;
    const { status, page = 1, limit = 10 } = req.query;

    const query = { userId };
    if (status) {
      query.status = status;
    }

    const transactions = await CreditTransaction.find(query)
      .sort({ createdAt: -1 })
      .limit(limit * 1)
      .skip((page - 1) * limit)
      .populate('approvedBy', 'businessName email');

    const total = await CreditTransaction.countDocuments(query);

    res.json({
      transactions,
      pagination: {
        page: parseInt(page),
        limit: parseInt(limit),
        total,
        pages: Math.ceil(total / limit)
      }
    });

  } catch (err) {
    console.error('Get User Transactions Error:', err);
    res.status(500).json({ msg: 'Server error', error: err.message });
  }
};

// ✅ GET ALL TRANSACTIONS (Admin only)
const getAllTransactions = async (req, res) => {
  try {
    const { status, userId, page = 1, limit = 10 } = req.query;

    const query = {};
    if (status) query.status = status;
    if (userId) query.userId = userId;

    const transactions = await CreditTransaction.find(query)
      .sort({ createdAt: -1 })
      .limit(limit * 1)
      .skip((page - 1) * limit)
      .populate('userId', 'businessName email tier')
      .populate('approvedBy', 'businessName email');

    const total = await CreditTransaction.countDocuments(query);

    res.json({
      transactions,
      pagination: {
        page: parseInt(page),
        limit: parseInt(limit),
        total,
        pages: Math.ceil(total / limit)
      }
    });

  } catch (err) {
    console.error('Get All Transactions Error:', err);
    res.status(500).json({ msg: 'Server error', error: err.message });
  }
};

// ✅ GET USER CREDIT STATUS
const getCreditStatus = async (req, res) => {
  try {
    const userId = req.user.id;

    const user = await User.findById(userId).select('tier creditLimit usedCredit');
    if (!user) {
      return res.status(404).json({ msg: 'User not found' });
    }

    // Get pending transactions
    const pendingTransactions = await CreditTransaction.find({
      userId,
      status: 'pending'
    }).select('amount createdAt');

    // Get approved transactions
    const approvedTransactions = await CreditTransaction.find({
      userId,
      status: 'approved'
    }).select('amount dueDate createdAt');

    res.json({
      tier: user.tier,
      creditLimit: user.creditLimit,
      usedCredit: user.usedCredit,
      availableCredit: user.creditLimit - user.usedCredit,
      pendingRequests: pendingTransactions,
      activeCredits: approvedTransactions
    });

  } catch (err) {
    console.error('Get Credit Status Error:', err);
    res.status(500).json({ msg: 'Server error', error: err.message });
  }
};

module.exports = {
  requestCredit,
  approveCredit,
  rejectCredit,
  repayCredit,
  getUserTransactions,
  getAllTransactions,
  getCreditStatus
};