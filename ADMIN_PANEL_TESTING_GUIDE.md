# Admin Panel - Complete Testing Guide

## 📋 Test Scenarios

### Setup Test Data in MongoDB

Before testing, create sample users in MongoDB:

```javascript
// Create Admin User
db.users.insertOne({
  role: "admin",
  email: "admin@ospera.com",
  password: "$2a$10$hashedpassword...",  // Use bcrypt
  businessName: "OSPERA Admin",
  status: "approved",
  twoFAEnabled: true,
  twoFAVerified: true,
  createdAt: new Date()
})

// Create Pending Supplier
db.users.insertOne({
  role: "supplier",
  email: "supplier1@test.com",
  password: "$2a$10$hashedpassword...",
  businessName: "Test Supplier Co",
  authorizedPerson: "Ahmed Khan",
  location: "Karachi, Pakistan",
  contact: "03001234567",
  primaryContact: "03001234567",
  secondaryContact: "03009876543",
  cnic: "12345-6789012-3",
  ntn: "1234567890",
  stn: "0987654321",
  website: "supplier.example.com",
  description: "Quality supplier for industrial goods",
  status: "pending",
  createdAt: new Date()
})

// Create Pending Consumer
db.users.insertOne({
  role: "consumer",
  email: "consumer1@test.com",
  password: "$2a$10$hashedpassword...",
  businessName: "Consumer Business",
  authorizedPerson: "Fatima Ahmed",
  location: "Lahore, Pakistan",
  contact: "03005555555",
  cnic: "98765-4321098-7",
  status: "pending",
  createdAt: new Date()
})

// Create Pending Investor
db.users.insertOne({
  role: "investor",
  email: "investor1@test.com",
  password: "$2a$10$hashedpassword...",
  businessName: "Investment Fund Ltd",
  authorizedPerson: "Ali Hassan",
  location: "Islamabad, Pakistan",
  contact: "03001111111",
  investmentCapacity: "$100,000 - $500,000",
  monthlyBusiness: "$50,000+",
  status: "pending",
  createdAt: new Date()
})
```

---

## ✅ Test Case 1: Admin Login

**Expected Result**: Admin can log in and access admin panel

### Steps:
1. Launch Flutter app
2. Select "Admin" role
3. Enter email: `admin@ospera.com`
4. Enter password: `Admin@123`
5. Complete 2FA verification
6. Should see admin welcome screen with 4 buttons

### Expected Output:
- ✅ Admin Dashboard displays
- ✅ 4 buttons visible (Supplier, Investor, Consumer, Pending Request)
- ✅ No "NotInitializedError" appears

---

## ✅ Test Case 2: View Pending Requests - Suppliers

**Expected Result**: Admin can view all pending suppliers

### Steps:
1. From Admin Dashboard, click "Pending Request"
2. Should see 3 tabs: Suppliers Pending, Consumers Pending, Investors Pending
3. Suppliers Pending tab should be active by default
4. Should see list of pending suppliers

### Expected Output:
- ✅ Tab interface displays correctly
- ✅ Supplier list shows pending suppliers
- ✅ Each supplier card shows:
  - Business name
  - Contact person
  - Email
  - Phone number
  - "View KYC" button

---

## ✅ Test Case 3: View Pending Requests - Consumers

**Expected Result**: Admin can switch to consumer pending tab

### Steps:
1. From Pending Requests screen, click "Consumers Pending" tab
2. Should see list of pending consumers

### Expected Output:
- ✅ Tab switches without error
- ✅ Consumer list displays
- ✅ Shows pending consumers only

---

## ✅ Test Case 4: View Pending Requests - Investors

**Expected Result**: Admin can switch to investor pending tab

### Steps:
1. From Pending Requests screen, click "Investors Pending" tab
2. Should see list of pending investors

### Expected Output:
- ✅ Tab switches without error
- ✅ Investor list displays
- ✅ Shows pending investors only

---

## ✅ Test Case 5: View KYC Details

**Expected Result**: Admin can view complete KYC information

### Steps:
1. From Pending Requests (any tab), click "View KYC" button
2. Should navigate to KYC Details screen
3. Verify all information displays:
   - Contact Information section
   - Business Information section
   - KYC/Registration Details section
   - Business Capacity section (if applicable)
   - Additional Information (timestamps)

### Expected Output:
- ✅ KYC Details screen shows heading "KYC Details"
- ✅ All user information displays correctly
- ✅ Two action buttons: "Accept" and "Reject"
- ✅ No data is missing or corrupted

---

## ✅ Test Case 6: Accept Pending User (Approve)

**Expected Result**: Admin can accept a pending user, user moves to approved list

### Steps:
1. From KYC Details screen, click "Accept" button
2. Should see success message: "Supplier approved successfully!"
3. Should return to Pending Requests screen
4. Refresh the list (swipe down)
5. Accepted user should no longer appear in pending list

### Expected Output:
- ✅ Success message displays
- ✅ User removed from pending list
- ✅ User status changed to "approved" in MongoDB
- ✅ User now appears in appropriate section (Supplier/Consumer/Investor)

---

## ✅ Test Case 7: Reject Pending User

**Expected Result**: Admin can reject a pending user

### Steps:
1. From Pending Requests, click "View KYC" on a different user
2. Click "Reject" button
3. Confirmation dialog should appear: "Are you sure you want to reject this supplier?"
4. Click "Reject" to confirm
5. Should see: "Supplier rejected"
6. Return to Pending Requests
7. Rejected user should not appear in any tab

### Expected Output:
- ✅ Confirmation dialog appears
- ✅ Success message displays
- ✅ User removed from pending list
- ✅ User status changed to "rejected" in MongoDB

---

## ✅ Test Case 8: View Approved Suppliers

**Expected Result**: Admin can see all approved suppliers

### Steps:
1. From Admin Dashboard, click "Supplier" button
2. Should see list of all approved suppliers
3. Should NOT include pending or rejected suppliers

### Expected Output:
- ✅ Supplier list displays
- ✅ All users have status "approved"
- ✅ Shows business name, contact, email
- ✅ Click on supplier shows details (Admin Supplier Details screen)

---

## ✅ Test Case 9: View Approved Consumers

**Expected Result**: Admin can see all approved consumers

### Steps:
1. From Admin Dashboard, click "Consumer" button
2. Should see list of all approved consumers

### Expected Output:
- ✅ Consumer list displays
- ✅ All users have status "approved"
- ✅ Shows complete consumer information

---

## ✅ Test Case 10: View Approved Investors

**Expected Result**: Admin can see all approved investors

### Steps:
1. From Admin Dashboard, click "Investor" button
2. Should see list of all approved investors

### Expected Output:
- ✅ Investor list displays
- ✅ All users have status "approved"
- ✅ Shows investment capacity information

---

## ✅ Test Case 11: Error Handling - No Token

**Expected Result**: API returns 401 Unauthorized

### Steps:
1. Manually clear token from SharedPreferences
2. Try to access any admin endpoint
3. Should see error message

### Expected Output:
- ✅ Error message displays: "Failed to fetch"
- ✅ Retry button available
- ✅ No crash occurs

---

## ✅ Test Case 12: Error Handling - MongoDB Connection

**Expected Result**: App handles database connection errors gracefully

### Steps:
1. Stop MongoDB connection (disable internet or stop server)
2. Try to view pending requests
3. Should see error message

### Expected Output:
- ✅ Error message displays: "Error: Server error"
- ✅ Retry button available
- ✅ App doesn't crash

---

## ✅ Test Case 13: Logout Functionality

**Expected Result**: Admin can logout from admin panel

### Steps:
1. From Admin Dashboard, click "Logout" button
2. Should return to login screen
3. Try to access admin panel without login
4. Should redirect to login

### Expected Output:
- ✅ Logout successful
- ✅ Token removed from SharedPreferences
- ✅ Redirected to login screen
- ✅ Cannot access admin panel without re-login

---

## 🔍 MongoDB Verification Queries

After testing, verify data in MongoDB:

```javascript
// Check pending users by role
db.users.find({ status: "pending", role: "supplier" })
db.users.find({ status: "pending", role: "consumer" })
db.users.find({ status: "pending", role: "investor" })

// Check approved users
db.users.find({ status: "approved" })

// Check rejected users
db.users.find({ status: "rejected" })

// Check all admin actions
db.users.find({ role: "admin" })

// Verify timestamps updated
db.users.find({ status: "approved" }, { updatedAt: 1, status: 1 })
```

---

## 🚀 Performance Testing

### Load Testing
- Create 50 pending users
- Test if list loads in < 2 seconds
- Verify smooth scrolling

### Response Time
- Average API response: < 500ms
- Tab switching: < 100ms
- KYC loading: < 1s

---

## 📊 Test Results Template

| Test Case | Status | Notes |
|-----------|--------|-------|
| Admin Login | ✅ PASS | - |
| Pending Suppliers Tab | ✅ PASS | - |
| Pending Consumers Tab | ✅ PASS | - |
| Pending Investors Tab | ✅ PASS | - |
| View KYC Details | ✅ PASS | - |
| Accept User | ✅ PASS | - |
| Reject User | ✅ PASS | - |
| Approved Suppliers | ✅ PASS | - |
| Approved Consumers | ✅ PASS | - |
| Approved Investors | ✅ PASS | - |
| Error Handling | ✅ PASS | - |
| Logout | ✅ PASS | - |

---

## 🐛 Known Issues & Solutions

### Issue 1: "NotInitializedError"
**Cause**: dotenv not loaded before app start  
**Solution**: Ensure `await dotenv.load()` in main.dart

### Issue 2: Empty lists even with pending users
**Cause**: User role not matching filter  
**Solution**: Verify `role` field in MongoDB is exactly "supplier"/"consumer"/"investor"

### Issue 3: Buttons show loading spinner forever
**Cause**: API endpoint not found (404)  
**Solution**: Verify backend routes in admin.js match frontend URLs

### Issue 4: Accept/Reject button does nothing
**Cause**: Token expired or authentication failed  
**Solution**: Re-login and ensure token is valid

---

## 📞 Debugging Tips

### Check Backend Logs
```bash
npm start
# Look for MongoDB connection message and route logs
```

### Check Flutter Logs
```bash
flutter logs
# Look for HTTP request details and errors
```

### Test API Endpoints Directly
```bash
# Get admin token
curl -X POST http://localhost:5000/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{"email":"admin@ospera.com","password":"Admin@123"}'

# Get pending suppliers
curl -X GET http://localhost:5000/api/admin/pending/suppliers \
  -H "x-auth-token: TOKEN_HERE"
```

### MongoDB Compass Inspection
1. Connect to MongoDB Atlas via Compass
2. Check `users` collection
3. Filter by status and role to verify data

---

**Test Completed**: ___________  
**Tested By**: ___________  
**Date**: ___________  
**Status**: ✅ READY FOR PRODUCTION
