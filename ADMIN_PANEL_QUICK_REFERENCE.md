# 🎯 Admin Panel - Quick Reference Card

## 📱 Screen Navigation Flow

```
Login Screen
    ↓ (Select Admin Role)
2FA Verification
    ↓ (Complete 2FA)
Admin Welcome Screen (4 Buttons)
    ├─ Supplier → Approved Suppliers List
    ├─ Consumer → Approved Consumers List  
    ├─ Investor → Approved Investors List
    └─ Pending Request → Pending Requests Tabs
            ├─ Suppliers Pending (Tab 1)
            ├─ Consumers Pending (Tab 2)
            └─ Investors Pending (Tab 3)
                    ↓ (Click "View KYC")
                    KYC Details Screen
                    ├─ Accept Button → Approve User
                    └─ Reject Button → Reject User
```

---

## 🔑 Key API Endpoints

```
Backend Base URL: http://10.0.2.2:5000

Authentication:
POST   /api/auth/login
POST   /api/auth/verify-2fa

Admin Routes (requires admin role):
GET    /api/admin/pending
GET    /api/admin/pending/suppliers
GET    /api/admin/pending/consumers
GET    /api/admin/pending/investors
GET    /api/admin/suppliers
GET    /api/admin/consumers
GET    /api/admin/investors
POST   /api/admin/approve/:id
POST   /api/admin/reject/:id
GET    /api/admin/stats/dashboard
```

---

## 📊 Admin Panel Sections

### 1. Dashboard (4 Options)
| Option | Shows | Next Step |
|--------|-------|-----------|
| Supplier | All approved suppliers | View supplier details |
| Consumer | All approved consumers | View consumer details |
| Investor | All approved investors | View investor details |
| Pending Requests | Pending by role (3 tabs) | View KYC & approve/reject |

### 2. Pending Requests Tabs
| Tab | Shows | Action |
|-----|-------|--------|
| Suppliers Pending | Pending supplier signups | Accept/Reject via KYC |
| Consumers Pending | Pending consumer signups | Accept/Reject via KYC |
| Investors Pending | Pending investor signups | Accept/Reject via KYC |

### 3. KYC Details Screen
| Section | Fields |
|---------|--------|
| Contact Information | Name, Email, Phone (Primary & Secondary) |
| Business Information | Business Name, Location, Website, Description |
| KYC/Registration | CNIC, NTN, STN |
| Business Capacity | Investment Capacity, Monthly Business Volume |
| Additional Info | Registration Date, Last Updated |

---

## 🟢 User Status Flow

```
New Signup
    ↓
Status: PENDING
    ↓
Admin Reviews in "Pending Requests"
    ├─ Click "Accept"
    │  ↓
    │  Status: APPROVED
    │  User moves to respective list
    │  (Suppliers/Consumers/Investors)
    │
    └─ Click "Reject"
       ↓
       Status: REJECTED
       User removed from pending
```

---

## 🔐 Authentication

**Admin Login Credentials**:
- Email: `admin@ospera.com`
- Password: `Admin@123`
- Role: `admin`

**Token Storage**: Stored in SharedPreferences after login

**2FA**: Required for admin access

---

## 📋 Data Fields

### User Registration Fields
```
Basic:
- Email (unique)
- Password (hashed with bcrypt)
- Business Name
- Authorized Person
- Location

Contact:
- Primary Contact (phone)
- Secondary Contact (phone)
- Phone Number

KYC:
- CNIC (National ID)
- NTN (Tax ID)
- STN (Tax Status)

Additional:
- Website
- Description

Investment (for investors):
- Investment Capacity
- Monthly Business Volume

Status:
- pending (awaiting approval)
- approved (user approved by admin)
- rejected (user rejected by admin)
```

---

## 🔄 Complete Workflow Example

### Scenario: New Supplier Registration

1. **User Signs Up** as Supplier
   - Fills form with all details
   - Account created with status: PENDING

2. **Admin Logs In**
   - Navigates to "Pending Request"
   - Clicks "Suppliers Pending" tab
   - Sees new supplier in list

3. **Admin Reviews KYC**
   - Clicks "View KYC" button
   - Reviews all signup details
   - Verifies business information and KYC docs

4. **Admin Makes Decision**
   - **If Accept**: Clicks "Accept" button
     - User status → APPROVED
     - Returns to Pending Requests
     - Supplier removed from pending list
     - Supplier now appears in "Supplier" section
   
   - **If Reject**: Clicks "Reject" button
     - Sees confirmation dialog
     - Confirms rejection
     - User status → REJECTED
     - Supplier removed from all lists

5. **Approved Supplier Access**
   - Supplier can now use full features
   - Listed in admin's "Supplier" section
   - Can create products, manage orders, etc.

---

## ⚙️ Environment Configuration

### Backend (.env)
```env
MONGO_URI=mongodb+srv://username:password@cluster.mongodb.net/ospera_db
JWT_SECRET=secure_key_here
PORT=5000
NODE_ENV=development
```

### Frontend (.env)
```env
API_BASE_URL=http://10.0.2.2:5000  # Android Emulator
API_BASE_URL=http://localhost:5000  # Web/iOS
```

---

## 🧪 Quick Test Checklist

- [ ] Admin can login successfully
- [ ] Can see 4 buttons on dashboard
- [ ] Pending Requests shows 3 tabs
- [ ] Can switch between tabs smoothly
- [ ] Suppliers tab shows pending suppliers
- [ ] Consumers tab shows pending consumers
- [ ] Investors tab shows pending investors
- [ ] Can view KYC details
- [ ] Accept button works (user moved to approved)
- [ ] Reject button works (user removed from pending)
- [ ] Supplier section shows only approved suppliers
- [ ] Consumer section shows only approved consumers
- [ ] Investor section shows only approved investors
- [ ] Logout works correctly
- [ ] No errors appear (no "NotInitializedError")

---

## 🛠️ Common Issues & Fixes

| Issue | Cause | Fix |
|-------|-------|-----|
| NotInitializedError | dotenv not loaded | Add `await dotenv.load()` in main() |
| API 401 Unauthorized | No token or invalid | Re-login as admin |
| Empty pending list | No pending users in DB | Create test data in MongoDB |
| Accept/Reject fails | Backend not running | Start backend: `npm start` |
| Can't connect to API | Wrong API_BASE_URL | Update .env file |
| MongoDB connection failed | Wrong credentials | Check MONGO_URI in backend .env |

---

## 📱 UI Elements

### Admin Dashboard Cards
- 2x2 Grid layout
- Each card has icon + title
- Gradient background
- Rounded corners
- Elevation/shadow effect

### Lists
- Card-based layout
- Avatar with first letter of name
- Title (Business/Person Name)
- Subtitle (Contact info)
- Action button (View KYC/Details)

### KYC Details
- Header card with gradient
- Multiple information sections
- Accept (Green) & Reject (Red) buttons
- Scrollable content

### Tabs
- Top tab bar
- Icon + text
- Active tab highlighted
- Swipeable/tappable

---

## 📊 Data Counts

Quick query to check user counts:

```javascript
// MongoDB commands
db.users.countDocuments({ role: "supplier", status: "pending" })
db.users.countDocuments({ role: "supplier", status: "approved" })
db.users.countDocuments({ role: "consumer", status: "pending" })
db.users.countDocuments({ role: "investor", status: "pending" })
```

---

## 🎯 Success Metrics

✅ All pending requests properly categorized by role  
✅ KYC details display completely and accurately  
✅ Accept/Reject actions update database correctly  
✅ Approved users appear in correct sections  
✅ No errors or crashes during operation  
✅ API response time < 500ms  
✅ Smooth transitions between screens  
✅ Proper error handling with retry options  

---

## 🔄 Version History

| Version | Date | Changes |
|---------|------|---------|
| 1.0 | Jan 26, 2026 | Initial Admin Panel Complete |
| - | - | Tabbed Pending Requests |
| - | - | MongoDB Full Integration |
| - | - | Accept/Reject Functionality |

---

**Document**: Admin Panel Quick Reference  
**Status**: ✅ Ready for Use  
**Last Updated**: January 26, 2026
