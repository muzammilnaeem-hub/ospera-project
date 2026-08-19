const express = require('express');
const router = express.Router();
const { getAllProducts } = require('../controllers/productController');

// Fetch all products
router.get('/all', getAllProducts);

module.exports = router;