const express = require('express');
const router = express.Router();
const jwt = require('jsonwebtoken');
const speakeasy = require('speakeasy');
const QRCode = require('qrcode');
const User = require('../models/User');
const auth = require('../middleware/auth');

// ✅ SIGNUP Route with 2FA Setup
router.post('/signup', async (req, res) => {
  try {
    // Get all fields from request
    const { 
      role, 
      email, 
      password, 
      confirmPassword, 
      businessName, 
      authorizedPerson,
      personName, // Alternative field name from frontend
      contact, 
      primary, // Alternative field name from frontend
      secondary,
      phoneNumber,
      location,
      ntnStn,
      cnic,
      investment,
      monthlyBusiness
    } = req.body;

    // Validation
    if (!role || !email || !password) {
      console.log('Missing required fields:', { role, email, password: password ? 'provided' : 'missing' });
      return res.status(400).json({ msg: 'Please provide role, email, and password' });
    }

    if (password !== confirmPassword) {
      console.log('Password mismatch');
      return res.status(400).json({ msg: 'Passwords do not match' });
    }

    if (password.length < 6) {
      console.log('Password too short');
      return res.status(400).json({ msg: 'Password must be at least 6 characters' });
    }

    // Check if user already exists
    let user = await User.findOne({ email });
    if (user) {
      console.log('User already exists:', email);
      return res.status(400).json({ msg: 'User already exists with this email' });
    }

    // Generate 2FA secret
    const secret = speakeasy.generateSecret({
      name: `OSPERA (${email})`,
      issuer: 'OSPERA'
    });

    // Create new user with flexible field mapping
    user = new User({
      role,
      email,
      password,
      businessName: businessName || `${role}-${Date.now()}`,
      authorizedPerson: personName || authorizedPerson || email,
      contact: primary || contact || secondary || phoneNumber || '',
      phoneNumber: phoneNumber || primary || secondary || '',
      location: location || '',
      cnic: cnic || '',
      ntn: ntnStn || '',
      stn: ntnStn || '',
      investmentCapacity: investment || '',
      monthlyBusiness: monthlyBusiness || '',
      status: role === 'admin' ? 'approved' : 'pending',
      twoFASecret: secret.base32,
      twoFAEnabled: true,
      twoFAVerified: false
    });

    // Save user
    console.log('Creating user:', { email, role, businessName: user.businessName });
    await user.save();
    console.log('User saved successfully:', user._id);

    // Generate QR Code
    const qrCode = await QRCode.toDataURL(secret.otpauth_url);

    return res.status(201).json({
      msg: 'Signup successful! Please setup 2FA.',
      token: null,
      requiresTwoFA: true,
      user: {
        id: user._id,
        role: user.role,
        email: user.email,
        status: user.status
      },
      twoFASetup: {
        qrCode: qrCode,
        secret: secret.base32,
        manualEntry: secret.otpauth_url
      }
    });

  } catch (err) {
    console.error('Signup error details:', err);
    res.status(500).json({ msg: 'Server error during signup', error: err.message });
  }
});

// ✅ Setup 2FA - Verify and save 2FA
router.post('/setup-2fa', async (req, res) => {
  try {
    const { userId, token } = req.body;

    if (!userId || !token) {
      return res.status(400).json({ msg: 'User ID and 2FA token required' });
    }

    const user = await User.findById(userId);
    if (!user) {
      return res.status(404).json({ msg: 'User not found' });
    }

    // Verify the 2FA token
    const verified = speakeasy.totp.verify({
      secret: user.twoFASecret,
      encoding: 'base32',
      token: token,
      window: 2
    });

    if (!verified) {
      return res.status(400).json({ msg: 'Invalid 2FA token. Please try again.' });
    }

    // Generate backup codes
    const backupCodes = [];
    for (let i = 0; i < 10; i++) {
      backupCodes.push(Math.random().toString(36).substr(2, 8).toUpperCase());
    }

    // Update user
    user.twoFAVerified = true;
    user.twoFABackupCodes = backupCodes;
    await user.save();

    return res.json({
      msg: '2FA setup completed successfully!',
      backupCodes: backupCodes,
      user: {
        id: user._id,
        role: user.role,
        email: user.email
      }
    });

  } catch (err) {
    console.error('2FA setup error:', err);
    res.status(500).json({ msg: 'Server error during 2FA setup', error: err.message });
  }
});

// ✅ LOGIN Route
router.post('/login', async (req, res) => {
  try {
    const { email, password } = req.body;

    if (!email || !password) {
      return res.status(400).json({ msg: 'Please provide email and password' });
    }

    // Find user
    const user = await User.findOne({ email });
    if (!user) {
      return res.status(401).json({ msg: 'Invalid email or password' });
    }

    // Check password
    const isPasswordValid = await user.comparePassword(password);
    if (!isPasswordValid) {
      return res.status(401).json({ msg: 'Invalid email or password' });
    }

    // Check approval status
    if (user.status === 'pending') {
      return res.status(403).json({ 
        msg: 'Your account is pending admin approval. Please wait.',
        status: 'pending'
      });
    }

    if (user.status === 'rejected') {
      return res.status(403).json({ 
        msg: 'Your account has been rejected.',
        status: 'rejected'
      });
    }

    // Check 2FA requirement
    if (user.twoFAEnabled && !user.twoFAVerified) {
      return res.status(403).json({
        msg: 'Please complete 2FA setup first',
        requiresTwoFA: true,
        userId: user._id,
        email: user.email
      });
    }

    // If 2FA is enabled, return 2FA challenge
    if (user.twoFAEnabled && user.twoFAVerified) {
      // Generate temporary session token
      const tempToken = jwt.sign(
        { userId: user._id, email: user.email, temp: true },
        process.env.JWT_SECRET,
        { expiresIn: '5m' }
      );

      return res.json({
        msg: 'Enter 2FA code',
        requiresTwoFACode: true,
        tempToken: tempToken,
        user: {
          id: user._id,
          email: user.email,
          role: user.role
        }
      });
    }

    // Create JWT token (if 2FA not enabled)
    const payload = {
      user: {
        id: user._id,
        role: user.role,
        email: user.email
      }
    };

    const jwtToken = jwt.sign(payload, process.env.JWT_SECRET, { expiresIn: '24h' });

    res.json({
      msg: 'Login successful!',
      token: jwtToken,
      user: {
        id: user._id,
        role: user.role,
        email: user.email,
        status: user.status,
        businessName: user.businessName
      }
    });

  } catch (err) {
    console.error('Login error:', err);
    res.status(500).json({ msg: 'Server error during login', error: err.message });
  }
});

// ✅ Verify 2FA Code
router.post('/verify-2fa', async (req, res) => {
  try {
    const { tempToken, code, useBackupCode } = req.body;

    if (!tempToken || !code) {
      return res.status(400).json({ msg: 'Temporary token and 2FA code required' });
    }

    // Verify temp token
    let decoded;
    try {
      decoded = jwt.verify(tempToken, process.env.JWT_SECRET);
      if (!decoded.temp) {
        throw new Error('Invalid token type');
      }
    } catch (err) {
      return res.status(401).json({ msg: 'Invalid or expired 2FA session' });
    }

    const user = await User.findById(decoded.userId);
    if (!user) {
      return res.status(404).json({ msg: 'User not found' });
    }

    let isValid = false;

    if (useBackupCode) {
      // Check backup code
      const codeIndex = user.twoFABackupCodes.indexOf(code.toUpperCase());
      if (codeIndex !== -1) {
        isValid = true;
        // Remove used backup code
        user.twoFABackupCodes.splice(codeIndex, 1);
        await user.save();
      }
    } else {
      // Verify TOTP token
      isValid = speakeasy.totp.verify({
        secret: user.twoFASecret,
        encoding: 'base32',
        token: code,
        window: 2
      });
    }

    if (!isValid) {
      return res.status(401).json({ msg: 'Invalid 2FA code' });
    }

    // Create final JWT token
    const payload = {
      user: {
        id: user._id,
        role: user.role,
        email: user.email
      }
    };

    const jwtToken = jwt.sign(payload, process.env.JWT_SECRET, { expiresIn: '24h' });

    res.json({
      msg: '2FA verification successful!',
      token: jwtToken,
      user: {
        id: user._id,
        role: user.role,
        email: user.email,
        status: user.status,
        businessName: user.businessName
      }
    });

  } catch (err) {
    console.error('2FA verification error:', err);
    res.status(500).json({ msg: 'Server error during 2FA verification', error: err.message });
  }
});

// ✅ GET Current User (requires auth)
router.get('/me', auth, async (req, res) => {
  try {
    const user = await User.findById(req.user.id);
    res.json(user);
  } catch (err) {
    console.error('Get User Error:', err);
    res.status(500).json({ msg: 'Server error', error: err.message });
  }
});

// ✅ LOGOUT (Frontend handled, this is optional)
router.post('/logout', auth, (req, res) => {
  res.json({ msg: 'Logged out successfully' });
});

// ✅ UPDATE PROFILE
router.put('/profile', auth, async (req, res) => {
  try {
    const { businessName, authorizedPerson, contact, phoneNumber, website, description } = req.body;

    const user = await User.findById(req.user.id);

    if (businessName) user.businessName = businessName;
    if (authorizedPerson) user.authorizedPerson = authorizedPerson;
    if (contact) user.contact = contact;
    if (phoneNumber) user.phoneNumber = phoneNumber;
    if (website) user.website = website;
    if (description) user.description = description;

    user.updatedAt = new Date();
    await user.save();

    res.json({ msg: 'Profile updated', user });
  } catch (err) {
    console.error('Update Profile Error:', err);
    res.status(500).json({ msg: 'Server error', error: err.message });
  }
});

// ✅ CHECK SUPPLIER STATUS (frozen status)
router.get('/supplier/status', auth, async (req, res) => {
  try {
    const user = await User.findById(req.user.id);

    if (!user) {
      return res.status(404).json({ msg: 'User not found' });
    }

    // Get admin email
    const admin = await User.findOne({ role: 'admin' });
    const adminEmail = admin?.email || 'admin@ospera.com';

    res.json({
      frozen: user.frozen || false,
      freezeReason: user.freezeReason || null,
      freezeDate: user.freezeDate || null,
      adminEmail
    });
  } catch (err) {
    console.error('Check Status Error:', err);
    res.status(500).json({ msg: 'Server error', error: err.message });
  }
});

module.exports = router;
