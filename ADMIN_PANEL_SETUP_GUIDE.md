# Admin Panel Complete Setup Guide

## ✅ Overview
This guide explains the complete Admin Panel setup with MongoDB integration. The Admin Panel has 4 main sections and a Pending Requests management system.

---

## 🎯 Admin Panel Features

### 1. **Main Admin Dashboard** (4 Buttons)
   - **Supplier**: View all approved suppliers
   - **Investor**: View all approved investors  
   - **Consumer**: View all approved consumers
   - **Pending Requests**: Manage pending user registrations

### 2. **Pending Requests Management**
   - Three tabs: **Suppliers Pending**, **Consumers Pending**, **Investors Pending**
   - View all pending signup requests by role
   - Click "View KYC" to see full details
   - Accept or Reject each pending request

### 3. **KYC Details Screen**
   - Displays complete signup information:
     - Contact Information (Name, Email, Phone)
     - Business Information (Business Name, Location, Website)
     - KYC/Registration Details (CNIC, NTN, STN)
     - Business Capacity (Investment, Monthly Volume)
   - **Accept Button**: Approves user → Moves to approved list
   - **Reject Button**: Rejects user → Removes from pending list

---

## 🔧 Backend Setup

### Prerequisites
- Node.js v14+ installed
- MongoDB Atlas account (or local MongoDB)
- Environment variables configured

### MongoDB Atlas Connection

1. **Update `.env` file** in `backend/` folder:
```env
MONGO_URI=mongodb+srv://YOUR_USERNAME:YOUR_PASSWORD@YOUR_CLUSTER.mongodb.net/ospera_db?retryWrites=true&w=majority
JWT_SECRET=your_secure_jwt_secret_key_here
PORT=5000
NODE_ENV=development
```

2. **MongoDB Collections Created Automatically**:
   - `users` - Stores all user data (suppliers, consumers, investors, admins)

### Admin Routes Available

```
GET  /api/admin/pending                    - All pending users
GET  /api/admin/pending/suppliers          - Pending suppliers only
GET  /api/admin/pending/consumers          - Pending consumers only
GET  /api/admin/pending/investors          - Pending investors only
GET  /api/admin/suppliers                  - Approved suppliers
GET  /api/admin/consumers                  - Approved consumers
GET  /api/admin/investors                  - Approved investors
POST /api/admin/approve/:id                - Approve pending user
POST /api/admin/reject/:id                 - Reject pending user
GET  /api/admin/stats/dashboard            - Dashboard statistics
```

### Start Backend Server

```bash
cd backend
npm install
npm start
```

Expected output:
```
╔════════════════════════════════════════╗
║   🚀 OSPERA Backend Server Running    ║
║   Port: 5000                           ║
║   Environment: development             ║
╚════════════════════════════════════════╝
✅ MongoDB Connected: cluster0.mongodb.net
```

---

## 📱 Frontend Setup

### Flutter Configuration

1. **Update `.env` file** in `frontend/` folder:
```env
API_BASE_URL=http://10.0.2.2:5000  # For Android Emulator
API_BASE_URL=http://localhost:5000  # For Web/iOS
```

2. **Ensure `main.dart` has proper initialization**:
```dart
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load();  // Load environment variables
  runApp(const OsperaApp());
}
```

### Start Flutter App

```bash
cd frontend
flutter pub get
flutter run
```

---

## 🔐 Admin Login Credentials

To test the admin panel:

1. **Create admin account** (run once):
```javascript
// In MongoDB Atlas, create a user document:
{
  role: "admin",
  email: "admin@ospera.com",
  password: "Admin@123",  // Will be hashed
  businessName: "OSPERA Admin",
  status: "approved",
  createdAt: new Date()
}
```

2. **Login in App**:
   - Role Selection → Select "Admin"
   - Email: `admin@ospera.com`
   - Password: `Admin@123`
   - Complete 2FA verification
   - Access Admin Panel

---

## 📊 Admin Panel Workflow

### Step-by-Step Process:

1. **Admin Login** → 2FA Verification → Admin Dashboard (4 buttons)

2. **Click "Pending Requests"**:
   - Shows 3 tabs (Suppliers/Consumers/Investors)
   - Each tab displays pending signups for that role

3. **Review Pending User**:
   - Click "View KYC" on any pending user
   - Review complete signup details

4. **Make Decision**:
   - **Accept**: User moves to "Approved" status
     - Suppliers → Appear in "Supplier" button
     - Consumers → Appear in "Consumer" button
     - Investors → Appear in "Investor" button
   - **Reject**: User removed from pending list

5. **View Approved Users**:
   - Click "Supplier"/"Consumer"/"Investor" to see all approved users
   - Only approved users display here

---

## 🗄️ MongoDB Schema

### User Model Fields

```javascript
{
  // Authentication
  email: String (unique),
  password: String (hashed),
  role: String (admin|supplier|consumer|investor),
  status: String (pending|approved|rejected),
  
  // Business Info
  businessName: String,
  authorizedPerson: String,
  location: String,
  contact: String,
  primaryContact: String,
  secondaryContact: String,
  
  // KYC Registration
  cnic: String,
  ntn: String,
  stn: String,
  
  // Investment/Business
  investmentCapacity: String,
  monthlyBusiness: String,
  
  // Additional
  website: String,
  description: String,
  phoneNumber: String,
  
  // 2FA
  twoFAEnabled: Boolean,
  twoFASecret: String,
  twoFAVerified: Boolean,
  
  // Timestamps
  createdAt: Date,
  updatedAt: Date,
  lastLogin: Date
}
```

---

## 🐛 Troubleshooting

### Error: "Instance of NotInitializedError"

**Solution**: Ensure `dotenv.load()` is called in `main.dart` before `runApp()`:

```dart
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load();  // THIS IS REQUIRED
  runApp(const OsperaApp());
}
```

### Error: "Failed to fetch pending requests (401)"

**Solution**: Check that:
1. Admin is properly logged in (token in SharedPreferences)
2. Backend is running and connected to MongoDB
3. Admin account has `role: "admin"` in database
4. JWT_SECRET in backend `.env` is correct

### MongoDB Connection Failed

**Solution**:
1. Verify MONGO_URI is correct in `.env`
2. Check MongoDB Atlas IP whitelist includes your IP
3. Ensure database credentials are correct
4. Test connection: `mongosh "mongodb+srv://..."`

### API Returns Empty Array for Pending Users

**Solution**:
1. Check that test users with `status: "pending"` exist in MongoDB
2. Verify role field is set correctly
3. Run database health check:
```javascript
// In MongoDB compass or shell
db.users.find({ status: "pending" })
```

---

## 📋 API Testing

### Test with cURL:

```bash
# 1. Login as admin
curl -X POST http://localhost:5000/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{"email":"admin@ospera.com","password":"Admin@123"}'

# Save the token from response

# 2. Get pending suppliers
curl -X GET http://localhost:5000/api/admin/pending/suppliers \
  -H "x-auth-token: YOUR_TOKEN"

# 3. Approve user
curl -X POST http://localhost:5000/api/admin/approve/USER_ID \
  -H "x-auth-token: YOUR_TOKEN"
```

---

## ✨ Features Summary

| Feature | Status | Description |
|---------|--------|-------------|
| Admin Authentication | ✅ Complete | Login with 2FA |
| Pending Requests (Tabbed) | ✅ Complete | 3 tabs (Supplier/Consumer/Investor) |
| KYC Details Screen | ✅ Complete | Full signup information display |
| Accept Functionality | ✅ Complete | Approve pending users |
| Reject Functionality | ✅ Complete | Reject pending users |
| Approved Users List | ✅ Complete | View all approved by role |
| MongoDB Integration | ✅ Complete | Full CRUD operations |
| Error Handling | ✅ Complete | User-friendly error messages |

---

## 🚀 Deployment Checklist

- [ ] MongoDB Atlas cluster configured
- [ ] MONGO_URI in backend `.env` updated
- [ ] Backend `.env` JWT_SECRET changed to secure key
- [ ] Frontend `.env` API_BASE_URL set correctly
- [ ] Admin account created in MongoDB
- [ ] Backend server running without errors
- [ ] Frontend app connecting to backend successfully
- [ ] All 4 admin panel buttons working
- [ ] Pending requests filtering by role working
- [ ] Accept/Reject functionality tested
- [ ] Approved users appearing in correct sections

---

## 📞 Support

For issues or questions, check:
1. Backend logs: `npm start` output
2. Flutter logs: `flutter logs`
3. MongoDB connection status
4. Network requests in browser DevTools (F12)
5. Check browser console for detailed errors

---

**Last Updated**: January 26, 2026  
**Version**: 1.0 - Complete Admin Panel with MongoDB
