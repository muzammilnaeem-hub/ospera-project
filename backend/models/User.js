const mongoose = require('mongoose');
const bcrypt = require('bcryptjs');

const UserSchema = new mongoose.Schema({
  role: { 
    type: String, 
    enum: ['supplier', 'consumer', 'investor', 'admin'], 
    required: true 
  },
  // Common Fields
  email: { 
    type: String, 
    required: true, 
    unique: true,
    lowercase: true,
    match: /.+\@.+\..+/
  },
  password: { 
    type: String, 
    required: true,
    minlength: 6
  },
  status: { 
    type: String, 
    enum: ['pending', 'approved', 'rejected'], 
    default: 'pending' 
  },
  
  // Supplier/Consumer/Investor Fields
  businessName: {
    type: String,
    required: function() { return this.role !== 'admin'; }
  },
  authorizedPerson: String,
  location: String,
  contact: String,
  primaryContact: String,
  secondaryContact: String,
  
  // Business Registration Fields
  cnic: String,
  ntn: String,
  stn: String,
  
  // Investor-specific
  investmentCapacity: String,
  monthlyBusiness: String,
  investmentAgreementAccepted: {
    type: Boolean,
    default: false
  },
  investmentAgreementAcceptedAt: Date,
  monthlyRejectionCount: {
    type: Number,
    default: 0
  },
  investmentBlacklisted: {
    type: Boolean,
    default: false
  },
  investmentBlacklistReason: String,
  investmentBlacklistDate: Date,
  
  // Credit Tier System
  tier: {
    type: String,
    enum: ['Bronze', 'Silver', 'Gold', 'Platinum'],
    default: 'Bronze'
  },
  // Priority Tier System (1, 2, 3)
  priorityTier: {
    type: Number,
    enum: [1, 2, 3],
    default: null
  },
  creditLimit: {
    type: Number,
    default: function() {
      const tierLimits = {
        'Bronze': 50000,
        'Silver': 100000,
        'Gold': 250000,
        'Platinum': 500000
      };
      return tierLimits[this.tier] || 50000;
    },
    min: 0
  },
  usedCredit: {
    type: Number,
    default: 0,
    min: 0
  },
  
  // General Info
  username: String,
  fullName: String,

  // 2FA Fields
  twoFAEnabled: { 
    type: Boolean, 
    default: true 
  },
  twoFASecret: String,
  twoFABackupCodes: [String],
  twoFAVerified: { 
    type: Boolean, 
    default: false 
  },
  phoneNumber: String,
  website: String,
  description: String,
  
  // Account status
  frozen: { 
    type: Boolean, 
    default: false 
  },
  freezeReason: String,
  freezeDate: Date,
  
  // Timestamps
  createdAt: { 
    type: Date, 
    default: Date.now 
  },
  updatedAt: {
    type: Date,
    default: Date.now
  },
  
  // Last login
  lastLogin: Date
});

// Hash password before saving
UserSchema.pre('save', async function(next) {
  if (!this.isModified('password')) return next();
  
  try {
    const salt = await bcrypt.genSalt(10);
    this.password = await bcrypt.hash(this.password, salt);
    next();
  } catch (err) {
    next(err);
  }
});

// Validate credit usage before saving
UserSchema.pre('save', function(next) {
  if (this.usedCredit > this.creditLimit) {
    const error = new Error('Used credit cannot exceed credit limit');
    return next(error);
  }
  next();
});

// Method to compare passwords
UserSchema.methods.comparePassword = async function(candidatePassword) {
  return await bcrypt.compare(candidatePassword, this.password);
};

// Method to update credit usage safely
UserSchema.methods.updateCreditUsage = function(amount) {
  const newUsedCredit = this.usedCredit + amount;
  if (newUsedCredit < 0) {
    throw new Error('Credit usage cannot be negative');
  }
  if (newUsedCredit > this.creditLimit) {
    throw new Error('Credit usage cannot exceed credit limit');
  }
  this.usedCredit = newUsedCredit;
  return this.save();
};

// Method to get available credit
UserSchema.methods.getAvailableCredit = function() {
  return this.creditLimit - this.usedCredit;
};

// Don't return password in queries
UserSchema.methods.toJSON = function() {
  const obj = this.toObject();
  delete obj.password;
  return obj;
};

module.exports = mongoose.model('User', UserSchema);
