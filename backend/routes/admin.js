const express = require('express');
const router = express.Router();
const auth = require('../middleware/auth');
const User = require('../models/User');
const InvestmentOpportunity = require('../models/InvestmentOpportunity');

// ✅ GET All Pending Users (Admin only)
router.get('/pending', auth, async (req, res) => {
  try {
    if (req.user.role !== 'admin') {
      return res.status(403).json({ msg: 'Forbidden - Admin access required' });
    }

    const pendings = await User.find({ status: 'pending' });
    res.json(pendings);
  } catch (err) {
    console.error('Get Pending Error:', err);
    res.status(500).json({ msg: 'Server error', error: err.message });
  }
});

// ✅ GET All Approved Users (Admin only)
router.get('/approved', auth, async (req, res) => {
  try {
    if (req.user.role !== 'admin') {
      return res.status(403).json({ msg: 'Forbidden - Admin access required' });
    }

    const approved = await User.find({ status: 'approved' });
    res.json(approved);
  } catch (err) {
    console.error('Get Approved Error:', err);
    res.status(500).json({ msg: 'Server error', error: err.message });
  }
});

// ✅ GET All Users (Admin only)
router.get('/all', auth, async (req, res) => {
  try {
    if (req.user.role !== 'admin') {
      return res.status(403).json({ msg: 'Forbidden - Admin access required' });
    }

    const users = await User.find();
    res.json(users);
  } catch (err) {
    console.error('Get All Users Error:', err);
    res.status(500).json({ msg: 'Server error', error: err.message });
  }
});

// ✅ APPROVE User (Admin only)
router.post('/approve/:id', auth, async (req, res) => {
  try {
    if (req.user.role !== 'admin') {
      return res.status(403).json({ msg: 'Forbidden - Admin access required' });
    }

    const user = await User.findById(req.params.id);
    if (!user) {
      return res.status(404).json({ msg: 'User not found' });
    }

    user.status = 'approved';
    user.updatedAt = new Date();
    await user.save();

    res.json({ msg: 'User approved successfully', user });
  } catch (err) {
    console.error('Approve User Error:', err);
    res.status(500).json({ msg: 'Server error', error: err.message });
  }
});

// ✅ REJECT User (Admin only)
router.post('/reject/:id', auth, async (req, res) => {
  try {
    if (req.user.role !== 'admin') {
      return res.status(403).json({ msg: 'Forbidden - Admin access required' });
    }

    const user = await User.findById(req.params.id);
    if (!user) {
      return res.status(404).json({ msg: 'User not found' });
    }

    user.status = 'rejected';
    user.updatedAt = new Date();
    await user.save();

    res.json({ msg: 'User rejected', user });
  } catch (err) {
    console.error('Reject User Error:', err);
    res.status(500).json({ msg: 'Server error', error: err.message });
  }
});

// ✅ GET Admin Dashboard Stats
router.get('/stats/dashboard', auth, async (req, res) => {
  try {
    if (req.user.role !== 'admin') {
      return res.status(403).json({ msg: 'Forbidden - Admin access required' });
    }

    const totalUsers = await User.countDocuments();
    const pendingUsers = await User.countDocuments({ status: 'pending' });
    const approvedUsers = await User.countDocuments({ status: 'approved' });
    const rejectedUsers = await User.countDocuments({ status: 'rejected' });
    
    const suppliers = await User.countDocuments({ role: 'supplier' });
    const consumers = await User.countDocuments({ role: 'consumer' });
    const investors = await User.countDocuments({ role: 'investor' });

    res.json({
      totalUsers,
      pendingUsers,
      approvedUsers,
      rejectedUsers,
      byRole: {
        suppliers,
        consumers,
        investors,
      },
    });
  } catch (err) {
    console.error('Dashboard Stats Error:', err);
    res.status(500).json({ msg: 'Server error', error: err.message });
  }
});

// ✅ GET All Suppliers (Approved only)
router.get('/suppliers', auth, async (req, res) => {
  try {
    if (req.user.role !== 'admin') {
      return res.status(403).json({ msg: 'Forbidden - Admin access required' });
    }

    const suppliers = await User.find({ 
      role: 'supplier', 
      status: 'approved' 
    });
    res.json(suppliers);
  } catch (err) {
    console.error('Get Suppliers Error:', err);
    res.status(500).json({ msg: 'Server error', error: err.message });
  }
});

// ✅ GET All Consumers (Approved only)
router.get('/consumers', auth, async (req, res) => {
  try {
    if (req.user.role !== 'admin') {
      return res.status(403).json({ msg: 'Forbidden - Admin access required' });
    }

    const consumers = await User.find({ 
      role: 'consumer', 
      status: 'approved' 
    });
    res.json(consumers);
  } catch (err) {
    console.error('Get Consumers Error:', err);
    res.status(500).json({ msg: 'Server error', error: err.message });
  }
});

// ✅ GET All Investors (Approved only)
router.get('/investors', auth, async (req, res) => {
  try {
    if (req.user.role !== 'admin') {
      return res.status(403).json({ msg: 'Forbidden - Admin access required' });
    }

    const investors = await User.find({
      role: 'investor',
      status: 'approved',
    }).lean();

    const investorIds = investors.map((investor) => investor._id);
    const opportunities = await InvestmentOpportunity.find({
      $or: [{ assignedInvestorId: { $in: investorIds } }, { investorId: { $in: investorIds } }],
    }).lean();

    const investorMetrics = new Map();
    for (const opportunity of opportunities) {
      const investorId = opportunity.assignedInvestorId?.toString() || opportunity.investorId?.toString();
      if (!investorId) continue;
      const metrics = investorMetrics.get(investorId) || {
        activeInvestments: 0,
        completedInvestments: 0,
        totalMonthlyInvestmentAmount: 0,
      };

      const amount = Number(String(opportunity.amount).replace(/[^0-9.]/g, '')) || 0;
      metrics.totalMonthlyInvestmentAmount += amount;
      if (['assigned', 'accepted', 'open'].includes(opportunity.status)) {
        metrics.activeInvestments += 1;
      } else if (['closed', 'rejected'].includes(opportunity.status)) {
        metrics.completedInvestments += 1;
      }
      investorMetrics.set(investorId, metrics);
    }

    const enrichedInvestors = investors.map((investor) => {
      const metrics = investorMetrics.get(investor._id.toString()) || {
        activeInvestments: 0,
        completedInvestments: 0,
        totalMonthlyInvestmentAmount: 0,
      };
      return {
        ...investor,
        totalMonthlyInvestmentAmount: metrics.totalMonthlyInvestmentAmount,
        activeInvestments: metrics.activeInvestments,
        completedInvestments: metrics.completedInvestments,
        currentInvestmentStatus: investor.investmentBlacklisted ? 'Blacklisted' : 'Active',
      };
    });

    res.json(enrichedInvestors);
  } catch (err) {
    console.error('Get Investors Error:', err);
    res.status(500).json({ msg: 'Server error', error: err.message });
  }
});

// ✅ GET Pending Suppliers (Admin only)
router.get('/pending/suppliers', auth, async (req, res) => {
  try {
    if (req.user.role !== 'admin') {
      return res.status(403).json({ msg: 'Forbidden - Admin access required' });
    }

    const suppliers = await User.find({ 
      role: 'supplier', 
      status: 'pending' 
    });
    res.json(suppliers);
  } catch (err) {
    console.error('Get Pending Suppliers Error:', err);
    res.status(500).json({ msg: 'Server error', error: err.message });
  }
});

// ✅ GET Pending Consumers (Admin only)
router.get('/pending/consumers', auth, async (req, res) => {
  try {
    if (req.user.role !== 'admin') {
      return res.status(403).json({ msg: 'Forbidden - Admin access required' });
    }

    const consumers = await User.find({ 
      role: 'consumer', 
      status: 'pending' 
    });
    res.json(consumers);
  } catch (err) {
    console.error('Get Pending Consumers Error:', err);
    res.status(500).json({ msg: 'Server error', error: err.message });
  }
});

// ✅ GET Pending Investors (Admin only)
router.get('/pending/investors', auth, async (req, res) => {
  try {
    if (req.user.role !== 'admin') {
      return res.status(403).json({ msg: 'Forbidden - Admin access required' });
    }

    const investors = await User.find({ 
      role: 'investor', 
      status: 'pending' 
    });
    res.json(investors);
  } catch (err) {
    console.error('Get Pending Investors Error:', err);
    res.status(500).json({ msg: 'Server error', error: err.message });
  }
});

// ✅ DELETE Consumer (Admin only)
router.delete('/consumer/:id', auth, async (req, res) => {
  try {
    if (req.user.role !== 'admin') {
      return res.status(403).json({ msg: 'Forbidden - Admin access required' });
    }

    const user = await User.findByIdAndDelete(req.params.id);
    if (!user) {
      return res.status(404).json({ msg: 'Consumer not found' });
    }

    res.json({ msg: 'Consumer deleted successfully', user });
  } catch (err) {
    console.error('Delete Consumer Error:', err);
    res.status(500).json({ msg: 'Server error', error: err.message });
  }
});

// ✅ Freeze/Unfreeze Supplier (Admin only)
router.post('/suppliers/:id/freeze', auth, async (req, res) => {
  try {
    if (req.user.role !== 'admin') {
      return res.status(403).json({ msg: 'Forbidden - Admin access required' });
    }

    const { id } = req.params;
    const { frozen, reason } = req.body;

    const user = await User.findById(id);
    if (!user) {
      return res.status(404).json({ msg: 'Supplier not found' });
    }

    user.frozen = frozen;
    if (frozen) {
      user.freezeReason = reason || 'Account frozen by admin';
      user.freezeDate = new Date();
    } else {
      user.freezeReason = null;
      user.freezeDate = null;
    }

    await user.save();

    res.json({
      msg: frozen ? 'Supplier account frozen' : 'Supplier account unfrozen',
      user
    });
  } catch (err) {
    console.error('Freeze/Unfreeze Error:', err);
    res.status(500).json({ msg: 'Server error', error: err.message });
  }
});

// ✅ UPDATE Consumer Tier (Admin only)
router.put('/consumers/:id/tier', auth, async (req, res) => {
  try {
    if (req.user.role !== 'admin') {
      return res.status(403).json({ msg: 'Forbidden - Admin access required' });
    }

    const { id } = req.params;
    const { tier } = req.body;

    if (!tier || !['Tier 1', 'Tier 2', 'Tier 3'].includes(tier)) {
      return res.status(400).json({ msg: 'Invalid tier. Must be Tier 1, Tier 2, or Tier 3' });
    }

    const user = await User.findById(id);
    if (!user) {
      return res.status(404).json({ msg: 'Consumer not found' });
    }

    if (user.role !== 'consumer') {
      return res.status(400).json({ msg: 'User is not a consumer' });
    }

    user.tier = tier;
    user.updatedAt = new Date();
    await user.save();

    res.json({
      msg: 'Consumer tier updated successfully',
      user: {
        _id: user._id,
        businessName: user.businessName,
        email: user.email,
        tier: user.tier,
        status: user.status
      }
    });
  } catch (err) {
    console.error('Update Consumer Tier Error:', err);
    res.status(500).json({ msg: 'Server error', error: err.message });
  }
});

// ✅ SET Consumer Priority Tier (Admin only)
router.put('/set-priority/:id', auth, async (req, res) => {
  try {
    if (req.user.role !== 'admin') {
      return res.status(403).json({ success: false, message: 'Forbidden - Admin access required' });
    }

    const { id } = req.params;
    const { priorityTier } = req.body;

    console.log('Setting priority tier for consumer:', id, 'tier:', priorityTier);

    // Validate priorityTier
    if (priorityTier === null || priorityTier === undefined) {
      return res.status(400).json({ success: false, message: 'priorityTier is required' });
    }

    if (![1, 2, 3].includes(Number(priorityTier))) {
      return res.status(400).json({ success: false, message: 'Invalid priorityTier. Must be 1, 2, or 3' });
    }

    const user = await User.findById(id);
    if (!user) {
      return res.status(404).json({ success: false, message: 'Consumer not found' });
    }

    if (user.role !== 'consumer') {
      return res.status(400).json({ success: false, message: 'User is not a consumer' });
    }

    user.priorityTier = Number(priorityTier);
    user.updatedAt = new Date();
    await user.save();

    console.log('Priority tier updated successfully for consumer:', id, 'new tier:', user.priorityTier);

    res.json({
      success: true,
      message: 'Tier updated successfully',
      consumer: {
        _id: user._id,
        businessName: user.businessName,
        email: user.email,
        priorityTier: user.priorityTier
      }
    });
  } catch (err) {
    console.error('Set Consumer Priority Tier Error:', err);
    res.status(500).json({ success: false, message: 'Error updating tier', error: err.message });
  }
});

module.exports = router;
