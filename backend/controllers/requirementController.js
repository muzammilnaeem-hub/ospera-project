const Requirement = require('../models/Requirement');
const Product = require('../models/Product');

// Create a new requirement
exports.createRequirement = async (req, res) => {
  try {
    const { consumerId, items } = req.body;

    // Validate input
    if (!consumerId || !items || !items.length) {
      return res.status(400).json({ error: 'Invalid input' });
    }

    const requirement = new Requirement({ consumerId, items });
    await requirement.save();

    res.status(201).json({ message: 'Requirement created successfully', requirement });
  } catch (error) {
    res.status(500).json({ error: 'Failed to create requirement' });
  }
};

// Fetch consumer requirements
exports.getConsumerRequirements = async (req, res) => {
  try {
    const { id } = req.params;
    const requirements = await Requirement.find({ consumerId: id });
    res.status(200).json(requirements);
  } catch (error) {
    res.status(500).json({ error: 'Failed to fetch requirements' });
  }
};

// Fetch supplier inquiries
exports.getSupplierInquiries = async (req, res) => {
  try {
    const { supplierId } = req.params;
    const inquiries = await Requirement.find({
      'items.supplierId': supplierId,
    });
    res.status(200).json(inquiries);
  } catch (error) {
    res.status(500).json({ error: 'Failed to fetch inquiries' });
  }
};

// Supplier response
exports.respondToRequirement = async (req, res) => {
  try {
    const { requirementId } = req.params;
    const { status } = req.body;

    if (!['accepted', 'rejected'].includes(status)) {
      return res.status(400).json({ error: 'Invalid status' });
    }

    const requirement = await Requirement.findById(requirementId);
    if (!requirement) {
      return res.status(404).json({ error: 'Requirement not found' });
    }

    requirement.status = status;
    await requirement.save();

    res.status(200).json({ message: 'Requirement updated successfully' });
  } catch (error) {
    res.status(500).json({ error: 'Failed to update requirement' });
  }
};