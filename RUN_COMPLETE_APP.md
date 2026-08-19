# OSPERA Complete Application - Quick Start Guide

## 🚀 Running the Complete System

### **Step 1: Start MongoDB**
Make sure MongoDB is running on your system (local or cloud)

### **Step 2: Start Backend Server**

```bash
cd c:\Users\mypc\Desktop\OSPERA_APP\ospera_app_final\backend
npm install
npm run dev
```

**Expected Output:**
```
╔════════════════════════════════════════╗
║   🚀 OSPERA Backend Server Running    ║
║   Port: 5000                           ║
║   Environment: development            ║
╚════════════════════════════════════════╝
```

### **Step 3: Start Flutter Frontend**

```bash
cd c:\Users\mypc\Desktop\OSPERA_APP\ospera_app_final\frontend
flutter pub get
flutter run
```

Or for Web:
```bash
flutter run -d chrome
```

## 📱 Testing the Complete Flow

### **1. Supplier Registration & Login**
1. Launch app → Select "Supplier" role
2. Fill signup form with business details
3. Complete 2FA setup
4. Login with credentials
5. **Status:** Pending Admin Approval

### **2. Admin Approval**
1. Open admin account
2. Go to "Pending Request"
3. View supplier KYC details
4. Click "Accept" to approve
5. **Result:** Supplier now appears in "Supplier" list

### **3. Supplier Access**
1. Supplier can now login successfully
2. Access supplier dashboard
3. View products, RFQs, orders

### **4. Admin Panel Features**
- **Welcome Screen:** View 4 main sections
- **Pending Requests:** Approve/reject new suppliers
- **Suppliers:** View approved suppliers with contact info
- **Investors:** View hardcoded investors (Mustakim, Zen)
- **Consumers:** CRUD operations on consumer database

## 🔑 Test Admin Account

**Email:** admin@ospera.com  
**Password:** admin123  
**Role:** Admin

(Create this in your database or signup as admin)

## 📊 Key Workflows

### **Workflow 1: New Supplier Registration**
```
Supplier Signs Up
     ↓
2FA Setup Required
     ↓
Status: Pending
     ↓
Admin Reviews KYC
     ↓
Admin Clicks Accept
     ↓
Supplier Can Login
     ↓
Appears in Supplier List
```

### **Workflow 2: Admin Management**
```
Admin Logs In
     ↓
Admin Welcome Screen
     ↓
Choose: Supplier/Investor/Consumer/Pending Request
     ↓
View/Manage/Approve/Delete
     ↓
Changes Saved to Database
```

## 🛠️ Configuration

### **Backend .env** 
```
MONGODB_URI=mongodb+srv://user:password@cluster.mongodb.net/ospera
JWT_SECRET=your_jwt_secret_key_here
PORT=5000
NODE_ENV=development
```

### **Frontend .env** (if using flutter_dotenv)
```
API_BASE_URL=http://10.0.2.2:5000
```

## 📋 API Endpoints Reference

### **Authentication**
```
POST /api/auth/signup          # Register new user
POST /api/auth/login           # User login
POST /api/auth/verify-2fa      # Verify 2FA code
```

### **Admin Operations**
```
GET  /api/admin/pending        # Get pending approvals
GET  /api/admin/suppliers      # Get approved suppliers
GET  /api/admin/consumers      # Get all consumers
GET  /api/admin/investors      # Get investors

POST /api/admin/approve/:id    # Approve user
POST /api/admin/reject/:id     # Reject user

DELETE /api/admin/consumer/:id # Delete consumer

GET  /api/admin/stats/dashboard # Get statistics
```

## 🎯 Admin Panel Features Summary

| Feature | Status | Details |
|---------|--------|---------|
| Welcome Screen | ✅ | 4 navigation buttons, logout |
| Pending Requests | ✅ | List + KYC details + Approve/Reject |
| Suppliers | ✅ | List of approved + detailed view |
| RFQ Management | ✅ | Shows hardcoded pending RFQs |
| Completed Orders | ✅ | Shows hardcoded completed orders |
| Contact Supplier | ✅ | Display name & email (copyable) |
| Investors | ✅ | 2 hardcoded investors (Mustakim, Zen) |
| Consumer CRUD | ✅ | Create, Read, Update, Delete operations |
| Consumer Search | ✅ | Search by name/email |
| Logout | ✅ | Clear token & return to login |

## 🔍 Testing Admin Features

### **Test 1: Approve Pending Supplier**
1. Admin login
2. Click "Pending Request"
3. See pending suppliers
4. Click "View KYC"
5. Review details
6. Click "Accept"
7. Verify success message
8. Go to "Supplier" → Supplier should appear

### **Test 2: View Supplier Details**
1. In "Supplier" section
2. Click "Details" on any supplier
3. View business info
4. Click "Pending RFQs" → See hardcoded RFQs
5. Click "View Completed Orders" → See hardcoded orders
6. Click "Contact This Supplier" → See email (copyable)

### **Test 3: Manage Consumers**
1. Click "Consumer"
2. Search for consumers
3. Click menu on consumer
4. Select "View Details" or "Delete"
5. Verify database is updated

### **Test 4: View Investors**
1. Click "Investor"
2. See Mustakim Corporation and Zen Corporation
3. Click "View" on any investor
4. See full details

## ⚡ Common Issues & Solutions

| Problem | Solution |
|---------|----------|
| "Cannot connect to server" | Make sure backend is running (npm run dev) |
| "Invalid token" | Logout and login again |
| "Pending request not showing" | Check database has suppliers with status='pending' |
| "Consumer delete fails" | Verify MongoDB connection and user has admin role |
| "2FA not working" | Check JWT secret matches in backend .env |
| "Flutter can't find API" | Update API_BASE_URL in constants.dart or .env |

## 📦 Project Structure

```
ospera_app_final/
├── backend/                  # Node.js/Express server
│   ├── routes/
│   │   ├── admin.js         # ✅ Updated with new endpoints
│   │   ├── auth.js
│   │   └── supplier.js
│   ├── models/
│   │   └── User.js          # MongoDB schema
│   ├── middleware/
│   │   └── auth.js
│   └── server.js
├── frontend/                 # Flutter app
│   ├── lib/
│   │   ├── screens/
│   │   │   ├── admin_welcome_screen.dart         # ✅ NEW
│   │   │   ├── admin_pending_requests.dart       # ✅ NEW
│   │   │   ├── admin_kyc_details.dart            # ✅ NEW
│   │   │   ├── admin_supplier_list.dart          # ✅ NEW
│   │   │   ├── admin_supplier_details.dart       # ✅ NEW
│   │   │   ├── admin_investor_list.dart          # ✅ NEW
│   │   │   ├── admin_consumer_list.dart          # ✅ NEW
│   │   │   └── [existing screens]
│   │   ├── services/
│   │   │   └── auth_service.dart
│   │   └── routes.dart       # ✅ Updated with new routes
│   └── pubspec.yaml
└── ADMIN_PANEL_SETUP.md      # ✅ NEW - Complete documentation
```

## 🎓 Next Steps

1. ✅ **Setup Complete** - All files created and configured
2. 🚀 **Run Backend** - Start Node.js server
3. 📱 **Run Frontend** - Launch Flutter app
4. 👤 **Create Admin Account** - Register as admin
5. 🧪 **Test Features** - Follow testing checklist
6. 🔧 **Customize** - Modify as per requirements

## 📞 Support

For detailed feature explanations, see: **ADMIN_PANEL_SETUP.md**

---

**Status:** ✅ Ready to Deploy  
**Version:** 1.0.0  
**Last Updated:** January 2026
