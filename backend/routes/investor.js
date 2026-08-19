const express = require('express');
const router = express.Router();
const auth = require('../middleware/auth');
const User = require('../models/User');
const InvestmentOpportunity = require('../models/InvestmentOpportunity');

const isAdmin = (user) => user?.role === 'admin';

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

router.get('/me', auth, async (req, res) => {
  try {
    const user = await User.findById(req.user.id).select('-password');
    if (!user) return res.status(404).json({ msg: 'Investor not found' });
    res.json(user);
  } catch (err) {
    console.error('Investor profile fetch error:', err);
    res.status(500).json({ msg: 'Server error', error: err.message });
  }
});

router.put('/profile', auth, async (req, res) => {
  try {
    const user = await User.findById(req.user.id);
    if (!user) return res.status(404).json({ msg: 'Investor not found' });

    const allowedFields = [
      'businessName',
      'authorizedPerson',
      'contact',
      'phoneNumber',
      'website',
      'description',
      'investmentCapacity',
      'monthlyBusiness',
      'location',
      'fullName',
    ];

    allowedFields.forEach((field) => {
      if (req.body[field] !== undefined) user[field] = req.body[field];
    });

    user.updatedAt = new Date();
    await user.save();

    res.json({ msg: 'Profile updated', user });
  } catch (err) {
    console.error('Investor profile update error:', err);
    res.status(500).json({ msg: 'Server error', error: err.message });
  }
});

router.post('/agreement/accept', auth, async (req, res) => {
  try {
    const user = await User.findById(req.user.id);
    if (!user) return res.status(404).json({ msg: 'Investor not found' });

    user.investmentAgreementAccepted = true;
    user.investmentAgreementAcceptedAt = new Date();
    user.updatedAt = new Date();
    await user.save();

    res.json({ msg: 'Agreement accepted successfully', user });
  } catch (err) {
    console.error('Agreement acceptance error:', err);
    res.status(500).json({ msg: 'Server error', error: err.message });
  }
});

router.get('/opportunities', auth, async (req, res) => {
  try {
    const investor = await User.findById(req.user.id);
    const filter = {
      $or: [
        { assignedInvestorId: req.user.id },
        { assignedInvestorId: null, status: { $in: ['open', 'assigned'] } },
      ],
    };

    let opportunities = await InvestmentOpportunity.find(filter).sort({ createdAt: -1 });

    if (!opportunities.length) {
      const seeded = [
        {
          title: 'Manufacturing Expansion Fund',
          sector: 'Manufacturing',
          amount: 'PKR 12.5M',
          roi: '16% annual',
          duration: '12 months',
          description: 'Short-term funding for factory expansion and equipment upgrades.',
          status: 'open',
          assignedAdmin: 'Admin Team A',
        },
        {
          title: 'Agri-Tech Supply Chain',
          sector: 'Agriculture',
          amount: 'PKR 8.2M',
          roi: '14% annual',
          duration: '9 months',
          description: 'Working capital to support cold storage logistics and distribution.',
          status: 'open',
          assignedAdmin: 'Admin Team B',
        },
        {
          title: 'Renewable Energy Pilot',
          sector: 'Energy',
          amount: 'PKR 15M',
          roi: '18% annual',
          duration: '18 months',
          description: 'Funding for a solar-powered operations pilot with strong demand.',
          status: 'assigned',
          assignedAdmin: 'Admin Team C',
        },
      ];

      opportunities = await InvestmentOpportunity.insertMany(seeded);
    }

    const response = opportunities.map((opportunity) => ({
      ...opportunity.toObject(),
      investorCanAct: !investor?.investmentBlacklisted,
    }));

    res.json(response);
  } catch (err) {
    console.error('Investor opportunities fetch error:', err);
    res.status(500).json({ msg: 'Server error', error: err.message });
  }
});

router.get('/records', auth, async (req, res) => {
  try {
    const records = await InvestmentOpportunity.find({
      investorId: req.user.id,
      status: 'accepted',
    }).sort({ updatedAt: -1 });

    res.json(records);
  } catch (err) {
    console.error('Investor records fetch error:', err);
    res.status(500).json({ msg: 'Server error', error: err.message });
  }
});

router.post('/opportunities/:id/accept', auth, async (req, res) => {
  try {
    const user = await User.findById(req.user.id);
    if (!user) return res.status(404).json({ msg: 'Investor not found' });
    if (user.investmentBlacklisted) {
      return res.status(403).json({ msg: 'Your investor account is blacklisted for this month.' });
    }

    const opportunity = await InvestmentOpportunity.findById(req.params.id);
    if (!opportunity) return res.status(404).json({ msg: 'Opportunity not found' });
    if (opportunity.status === 'accepted') {
      return res.status(400).json({ msg: 'Opportunity already accepted' });
    }

    opportunity.status = 'accepted';
    opportunity.investorId = user._id;
    opportunity.assignedInvestorId = user._id;
    opportunity.updatedAt = new Date();
    await opportunity.save();

    emitToRole(req, 'admin', 'investment_updated', { opportunity, investor: user });
    emitToUser(req, user._id.toString(), 'investment_updated', { opportunity, investor: user });

    res.json({ msg: 'Opportunity accepted successfully', opportunity, investor: user });
  } catch (err) {
    console.error('Opportunity accept error:', err);
    res.status(500).json({ msg: 'Server error', error: err.message });
  }
});

router.post('/opportunities/:id/reject', auth, async (req, res) => {
  try {
    const user = await User.findById(req.user.id);
    if (!user) return res.status(404).json({ msg: 'Investor not found' });

    const opportunity = await InvestmentOpportunity.findById(req.params.id);
    if (!opportunity) return res.status(404).json({ msg: 'Opportunity not found' });

    opportunity.status = 'rejected';
    opportunity.updatedAt = new Date();
    await opportunity.save();

    const nextCount = (user.monthlyRejectionCount || 0) + 1;
    user.monthlyRejectionCount = nextCount;

    if (nextCount >= 3) {
      user.investmentBlacklisted = true;
      user.investmentBlacklistReason = 'Reached the monthly rejection limit';
      user.investmentBlacklistDate = new Date();
    }

    user.updatedAt = new Date();
    await user.save();

    emitToRole(req, 'admin', 'investment_updated', { opportunity, investor: user });
    emitToUser(req, user._id.toString(), 'investment_updated', { opportunity, investor: user });

    res.json({
      msg: 'Opportunity rejected. The rejection count has been updated.',
      monthlyRejectionCount: nextCount,
      isBlacklisted: user.investmentBlacklisted,
      opportunity,
    });
  } catch (err) {
    console.error('Opportunity reject error:', err);
    res.status(500).json({ msg: 'Server error', error: err.message });
  }
});

router.get('/admin/opportunities', auth, async (req, res) => {
  try {
    if (!isAdmin(await User.findById(req.user.id))) {
      return res.status(403).json({ msg: 'Admin access required' });
    }

    const opportunities = await InvestmentOpportunity.find({}).sort({ createdAt: -1 });
    res.json(opportunities);
  } catch (err) {
    console.error('Admin opportunities fetch error:', err);
    res.status(500).json({ msg: 'Server error', error: err.message });
  }
});

router.post('/admin/opportunities', auth, async (req, res) => {
  try {
    const currentUser = await User.findById(req.user.id);
    if (!isAdmin(currentUser)) {
      return res.status(403).json({ msg: 'Admin access required' });
    }

    const {
      title,
      sector,
      amount,
      roi,
      duration,
      description,
      investorIds = [],
      assignedAdmin,
      adminNotes,
    } = req.body;

    if (!title || !sector || !amount || !investorIds.length) {
      return res.status(400).json({ msg: 'title, sector, amount and investorIds are required' });
    }

    const created = [];
    for (const investorId of investorIds) {
      const opportunity = await InvestmentOpportunity.create({
        title,
        sector,
        amount,
        roi,
        duration,
        description,
        status: 'assigned',
        assignedInvestorId: investorId,
        assignedAdmin: assignedAdmin || 'Admin Team',
        adminNotes: adminNotes || '',
      });
      created.push(opportunity);
    }

    res.json({ msg: 'Opportunities created successfully', opportunities: created });
  } catch (err) {
    console.error('Admin opportunity creation error:', err);
    res.status(500).json({ msg: 'Server error', error: err.message });
  }
});

router.put('/admin/opportunities/:id', auth, async (req, res) => {
  try {
    const currentUser = await User.findById(req.user.id);
    if (!isAdmin(currentUser)) {
      return res.status(403).json({ msg: 'Admin access required' });
    }

    const opportunity = await InvestmentOpportunity.findById(req.params.id);
    if (!opportunity) return res.status(404).json({ msg: 'Opportunity not found' });

    const { status, assignedAdmin, adminNotes } = req.body;
    if (status) opportunity.status = status;
    if (assignedAdmin !== undefined) opportunity.assignedAdmin = assignedAdmin;
    if (adminNotes !== undefined) opportunity.adminNotes = adminNotes;
    opportunity.updatedAt = new Date();
    await opportunity.save();

    res.json({ msg: 'Opportunity updated', opportunity });
  } catch (err) {
    console.error('Admin opportunity update error:', err);
    res.status(500).json({ msg: 'Server error', error: err.message });
  }
});

module.exports = router;
