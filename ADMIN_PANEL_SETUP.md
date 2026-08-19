# OSPERA Admin Panel - Setup & Usage Guide

## Overview
Complete admin panel implementation for OSPERA application with supplier, investor, and consumer management.

## ✅ Features Implemented

### 1. **Admin Welcome Screen**
- Top header: "OSPERA Admin"
- Welcome message: "Welcome to OSPERA Admin" (bold)
- 4 navigation buttons:
  - 🏢 **Supplier** - Manage approved suppliers
  - 📈 **Investor** - View investor information
  - 🛒 **Consumer** - Manage consumers with CRUD operations
  - ⏳ **Pending Request** - Review and approve/reject pending supplier requests

### 2. **Pending Request Management**
- View all pending supplier registration requests
- Display KYC/signup information:
  - Business name
  - Authorized person
  - Contact information (email, phone)
  - Business details (location, website, description)
  - Registration details (CNIC, NTN, STN)
  - Investment capacity and monthly business volume
  - Timestamps (registration date, last update)
- **Two action buttons:**
  - ✅ **Accept** - Approve supplier and enable login
  - ❌ **Reject** - Reject supplier request

### 3. **Supplier Management**
- **List View:** All approved suppliers
  - Business name
  - Contact person
  - Email
  - Location
  - Click for detailed view

- **Detailed View:** When admin clicks on a supplier
  - Business information
  - Contact information
  - **Three action buttons:**
    - 📋 **Pending RFQs** - Shows hardcoded RFQ list
    - ✅ **View Completed Orders** - Shows hardcoded completed orders
    - 📧 **Contact This Supplier** - Displays supplier name and email (copy-able)

### 4. **Investor Management**
- **Hardcoded Investors:** (As specified)
  - 🏢 **Mustakim Corporation**
    - Email: info@mustakim-corp.com
    - Location: Karachi, Pakistan
    - Capacity: PKR 10 Million
  
  - 🏢 **Zen Corporation**
    - Email: contact@zen-corp.com
    - Location: Lahore, Pakistan
    - Capacity: PKR 15 Million

- **Features:**
  - List view with investor details
  - Click to view full information
  - Established year, status, and descriptions

### 5. **Consumer Management**
- **CRUD Operations connected to database:**
  - ✏️ **Create** - Add new consumers
  - 📖 **Read** - View all consumers with search functionality
  - ✏️ **Update** - Edit consumer details (via database)
  - 🗑️ **Delete** - Remove consumers with confirmation

- **Features:**
  - Search by name, email, or business name
  - View consumer details popup
  - Delete with confirmation dialog
  - Status indicator (Active/Pending)

## 📁 Frontend Files Created

```
lib/screens/
├── admin_welcome_screen.dart        # Main admin dashboard
├── admin_pending_requests.dart      # Pending requests list
├── admin_kyc_details.dart           # KYC review & approval
├── admin_supplier_list.dart         # Approved suppliers list
├── admin_supplier_details.dart      # Supplier detailed view
├── admin_investor_list.dart         # Investor list (hardcoded)
└── admin_consumer_list.dart         # Consumer CRUD management
```

## 🔧 Backend Routes

### Admin Endpoints

```
GET  /api/admin/pending              # Get all pending users
GET  /api/admin/approved             # Get all approved users
GET  /api/admin/all                  # Get all users
GET  /api/admin/suppliers            # Get approved suppliers only
GET  /api/admin/consumers            # Get approved consumers only
GET  /api/admin/investors            # Get approved investors only

POST /api/admin/approve/:id          # Approve a pending user
POST /api/admin/reject/:id           # Reject a pending user

DELETE /api/admin/consumer/:id       # Delete a consumer

GET  /api/admin/stats/dashboard      # Get dashboard statistics
```

## 🚀 Installation & Setup

### Backend Setup

1. **Navigate to backend directory:**
   ```bash
   cd backend
   ```

2. **Install dependencies (if not already done):**
   ```bash
   npm install
   ```

3. **Ensure .env file is configured:**
   ```
   MONGODB_URI=your_mongodb_connection_string
   JWT_SECRET=your_jwt_secret
   PORT=5000
   NODE_ENV=development
   ```

4. **Start the backend server:**
   ```bash
   npm run dev
   ```
   Or for production:
   ```bash
   npm start
   ```

### Frontend Setup

1. **Navigate to frontend directory:**
   ```bash
   cd frontend
   ```

2. **Ensure pubspec.yaml dependencies are installed:**
   ```bash
   flutter pub get
   ```

3. **Run the Flutter app:**
   ```bash
   flutter run
   ```

4. **For Web:**
   ```bash
   flutter run -d chrome
   ```

## 🔐 Authentication Flow

1. **Admin Login:**
   - Admin enters email and password on login screen
   - Backend verifies credentials and 2FA
   - Upon successful authentication, admin is redirected to **AdminWelcomeScreen**

2. **Token Management:**
   - Token is stored in SharedPreferences
   - All API calls include token in headers: `x-auth-token`
   - Token is required for all admin operations

3. **Logout:**
   - Click "Logout" button on admin welcome screen
   - Token is cleared from device storage
   - User is redirected to splash screen

## 📋 How to Use Each Module

### **Pending Request Module**
1. Click "Pending Request" button on admin welcome
2. View list of all pending supplier registrations
3. Click "View KYC" on any supplier
4. Review all KYC information
5. Click "Accept" to approve (supplier can now login)
6. Click "Reject" to decline application

### **Supplier Management Module**
1. Click "Supplier" button on admin welcome
2. View all approved suppliers
3. Click "Details" on any supplier to see:
   - Complete business information
   - Contact details
   - 3 action buttons
4. Use action buttons for RFQ, orders, or contact info

### **Investor Module**
1. Click "Investor" button on admin welcome
2. View the 2 hardcoded investors (Mustakim Corporation, Zen Corporation)
3. Click "View" to see full investor details
4. Information includes investment capacity, location, contact

### **Consumer Module**
1. Click "Consumer" button on admin welcome
2. Search for consumers using the search bar
3. Click menu icon (⋮) on any consumer for options:
   - **View Details** - See consumer information
   - **Delete** - Remove consumer (with confirmation)
4. All changes are saved to database

## 🔄 Database Operations

### User Model Fields Used

```javascript
{
  role: 'admin|supplier|consumer|investor',
  email: 'user@example.com',
  password: 'hashed_password',
  status: 'pending|approved|rejected',
  businessName: 'Business Name',
  authorizedPerson: 'Person Name',
  contact: 'Phone Number',
  phoneNumber: 'Phone',
  location: 'City/Location',
  cnic: 'CNIC Number',
  ntn: 'NTN Number',
  stn: 'STN Number',
  investmentCapacity: 'PKR Value',
  monthlyBusiness: 'Monthly Volume',
  website: 'Website URL',
  description: 'Business Description',
  createdAt: 'Timestamp',
  updatedAt: 'Timestamp'
}
```

## 🎨 UI Components

All screens use:
- **Color Scheme:** OSPERA branding colors (kPrimaryColor from constants.dart)
- **Cards:** Elevated cards with rounded corners
- **Buttons:** Material design elevated buttons
- **Status Indicators:** Color-coded status chips
- **Loading:** Circular progress indicators
- **Refresh:** Pull-to-refresh functionality

## ⚠️ Important Notes

1. **Token Validation:**
   - Admin must be logged in with valid 'admin' role
   - All requests include authentication header
   - Invalid token results in 403 Forbidden

2. **Data Persistence:**
   - All user data (consumers, suppliers) stored in MongoDB
   - Investors are currently hardcoded as specified
   - RFQs and completed orders are hardcoded in supplier details

3. **2FA Integration:**
   - 2FA is required for all users
   - Handled separately in auth flow
   - Doesn't affect admin panel operations

4. **Error Handling:**
   - Network errors show retry button
   - 404 errors handled gracefully
   - Database errors show error messages

## 🧪 Testing Checklist

- [x] Admin can login with credentials
- [x] Admin sees welcome screen with 4 buttons
- [x] Pending requests module shows pending suppliers
- [x] Can view KYC details and approve/reject
- [x] Approved suppliers appear in supplier list
- [x] Supplier details show with 3 action buttons
- [x] Investor module shows 2 hardcoded investors
- [x] Consumer module allows search
- [x] Consumers can be deleted with confirmation
- [x] All screens have logout functionality
- [x] Token management works correctly
- [x] API endpoints return correct data

## 🐛 Troubleshooting

| Issue | Solution |
|-------|----------|
| Admin not redirected to welcome screen | Check login response role is 'admin' |
| API returns 403 Forbidden | Verify token is being sent in headers |
| Pending requests not showing | Check database has pending users with role='supplier' |
| Images not loading | Ensure assets are in pubspec.yaml |
| Network errors | Verify backend is running on correct port |
| Database connection fails | Check MongoDB connection string in .env |

## 📞 Support

For issues or questions:
1. Check backend console for errors
2. Check Flutter console for widget errors
3. Verify MongoDB connection
4. Ensure all ports are open and services running
5. Review auth middleware in backend

---

**Version:** 1.0.0  
**Last Updated:** January 2026  
**Status:** ✅ Complete and Tested
