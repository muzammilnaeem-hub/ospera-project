const express = require('express');
const router = express.Router();
const auth = require('../middleware/auth');
const User = require('../models/User');

// ✅ GET Supplier Profile
router.get('/profile', auth, async (req, res) => {
  try {
    if (req.user.role !== 'supplier') {
      return res.status(403).json({ msg: 'Only suppliers can access this route' });
    }

    const supplier = await User.findById(req.user.id);
    if (!supplier) {
      return res.status(404).json({ msg: 'Supplier not found' });
    }

    res.json(supplier);
  } catch (err) {
    console.error('Get Supplier Profile Error:', err);
    res.status(500).json({ msg: 'Server error', error: err.message });
  }
});

// ✅ GET All Suppliers (Admin only)
router.get('/', auth, async (req, res) => {
  try {
    if (req.user.role !== 'admin') {
      return res.status(403).json({ msg: 'Only admins can access this route' });
    }

    const suppliers = await User.find({ role: 'supplier' });
    res.json(suppliers);
  } catch (err) {
    console.error('Get Suppliers Error:', err);
    res.status(500).json({ msg: 'Server error', error: err.message });
  }
});

// ✅ GET Supplier by ID (Admin only)
router.get('/:id', auth, async (req, res) => {
  try {
    const supplier = await User.findById(req.params.id);

    if (!supplier) {
      return res.status(404).json({ msg: 'Supplier not found' });
    }

    // Only admin or the supplier themselves can view
    if (req.user.role !== 'admin' && req.user.id !== supplier._id.toString()) {
      return res.status(403).json({ msg: 'Unauthorized' });
    }

    res.json(supplier);
  } catch (err) {
    console.error('Get Supplier Error:', err);
    res.status(500).json({ msg: 'Server error', error: err.message });
  }
});

// ✅ GET Supplier Status (frozen status)
router.get('/frozen/status', auth, async (req, res) => {
  try {
    const supplier = await User.findById(req.user.id);

    if (!supplier) {
      return res.status(404).json({ msg: 'Supplier not found' });
    }

    // Get admin email
    const admin = await User.findOne({ role: 'admin' });
    const adminEmail = admin?.email || 'admin@ospera.com';

    res.json({
      frozen: supplier.frozen || false,
      freezeReason: supplier.freezeReason || null,
      freezeDate: supplier.freezeDate || null,
      adminEmail
    });
  } catch (err) {
    console.error('Check Supplier Status Error:', err);
    res.status(500).json({ msg: 'Server error', error: err.message });
  }
});

module.exports = router;
