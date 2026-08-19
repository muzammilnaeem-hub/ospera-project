const express = require('express');
const router = express.Router();
const {
  createRequirement,
  getConsumerRequirements,
  getSupplierInquiries,
  respondToRequirement,
} = require('../controllers/requirementController');

// Create a new requirement
router.post('/create', createRequirement);

// Fetch consumer requirements
router.get('/consumer/:id', getConsumerRequirements);

// Fetch supplier inquiries
router.get('/supplier/:supplierId', getSupplierInquiries);

// Supplier response
router.put('/supplier/respond/:requirementId', respondToRequirement);

module.exports = router;