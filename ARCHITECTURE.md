# 🏗️ OSPERA ARCHITECTURE DIAGRAM

## Complete System Architecture

```
┌────────────────────────────────────────────────────────────────────────────────┐
│                           INTERNET / USERS                                    │
└────────────────────────────────────────────────────────────────────────────────┘
                          │                            │
                    (Browser/Mobile)            (Mobile App)
                          │                            │
        ┌─────────────────▼────────────────────────────▼──────────────────┐
        │                                                                  │
        │              FRONTEND LAYER (Flutter)                           │
        │                                                                  │
        │  ┌──────────────┐  ┌──────────────┐  ┌────────────────────┐   │
        │  │ Splash       │  │ Role         │  │ Login/Signup       │   │
        │  │ Screen       │→ │ Selection    │→ │ Screen             │   │
        │  └──────────────┘  └──────────────┘  └────────────────────┘   │
        │                                              │                  │
        │                                              ▼                  │
        │                              ┌───────────────────────┐          │
        │                              │ JWT Token Storage     │          │
        │                              │ (SharedPreferences)   │          │
        │                              └───────────────────────┘          │
        │                                    │                            │
        │                          ┌─────────▼─────────┐                 │
        │                          │ Dashboard Router  │                 │
        │                          └─────────┬─────────┘                 │
        │                                    │                            │
        │                    ┌───────────────┼───────────────┐           │
        │                    │               │               │           │
        │              ┌─────▼─────┐  ┌─────▼─────┐  ┌─────▼──────┐    │
        │              │  Supplier  │  │   Admin   │  │ Consumer   │    │
        │              │ Dashboard  │  │ Dashboard │  │ Dashboard  │    │
        │              │            │  │           │  │            │    │
        │              │ ├─ Home    │  │ ├─Pending │  │ ├─Browse   │    │
        │              │ ├─Products │  │ ├─Approve │  │ ├─RFQ      │    │
        │              │ ├─Add Prod │  │ ├─Reject  │  │ ├─Orders   │    │
        │              │ ├─RFQs     │  │ ├─Stats   │  │ └─Pay      │    │
        │              │ ├─Orders   │  │ └─────────┘  └────────────┘    │
        │              │ └─Track    │                                    │
        │              └──────┬──────┘                                    │
        │                     │                                           │
        │                     │ HTTP/JSON + JWT                          │
        │                     │ (x-auth-token header)                    │
        └─────────────────────┼───────────────────────────────────────────┘
                              │
                              │ HTTPS (Production)
                              │ HTTP (Development)
                              │
        ┌─────────────────────▼───────────────────────────────────────────┐
        │                                                                  │
        │            BACKEND LAYER (Node.js + Express)                    │
        │                                                                  │
        │  PORT 5000 / http://localhost:5000                              │
        │                                                                  │
        │  ┌──────────────────────────────────────────────────────────┐  │
        │  │ EXPRESS SERVER                                           │  │
        │  │                                                          │  │
        │  │  ┌─────────────┐  ┌────────────┐  ┌──────────────────┐  │  │
        │  │  │  CORS       │  │  JSON      │  │ Error Handler    │  │  │
        │  │  │ Middleware  │→ │  Parser    │→ │ Middleware       │  │  │
        │  │  └─────────────┘  └────────────┘  └──────────────────┘  │  │
        │  │         │                                  ▲              │  │
        │  │         └──────────────┬───────────────────┘              │  │
        │  └──────────────────────┬─┴──────────────────────────────────┘  │
        │                         │                                       │
        │         ┌───────────────┼───────────────┬──────────────┐       │
        │         │               │               │              │       │
        │   ┌─────▼─────┐  ┌─────▼─────┐  ┌────▼────┐  ┌─────▼────┐   │
        │   │ Auth      │  │ Admin     │  │Supplier │  │  Health  │   │
        │   │ Routes    │  │ Routes    │  │ Routes  │  │  Check   │   │
        │   │           │  │           │  │         │  │          │   │
        │   │ Signup    │  │ Pending   │  │Profile  │  │ /health  │   │
        │   │ Login     │  │ Approve   │  │ Stats   │  │          │   │
        │   │ Profile   │  │ Reject    │  │ Get     │  │ Status   │   │
        │   │ Me        │  │ Stats     │  │ All     │  │ Check    │   │
        │   └──────┬────┘  └──────┬────┘  └────┬────┘  └──────────┘   │
        │          │             │             │                       │
        │          └─────────────┬─────────────┘                       │
        │                        │                                     │
        │          ┌─────────────▼──────────────┐                     │
        │          │  AUTH MIDDLEWARE           │                     │
        │          │  (JWT Validation)          │                     │
        │          │  Verify token              │                     │
        │          │  Extract user info         │                     │
        │          │  Check role/permissions    │                     │
        │          └─────────────┬──────────────┘                     │
        │                        │                                     │
        └────────────────────────┼─────────────────────────────────────┘
                                 │
                   ┌─────────────▼──────────────┐
                   │  DATABASE LAYER            │
                   │  (MongoDB Atlas)           │
                   │                            │
                   │  Cloud Server              │
                   │  mongodb+srv://...         │
                   │                            │
                   │  ┌────────────────────┐   │
                   │  │  USERS Collection  │   │
                   │  │                    │   │
                   │  │ _id: ObjectId      │   │
                   │  │ email: string      │   │
                   │  │ password: hashed   │   │
                   │  │ role: enum         │   │
                   │  │ status: enum       │   │
                   │  │ businessName: str  │   │
                   │  │ createdAt: date    │   │
                   │  │ ...                │   │
                   │  └────────────────────┘   │
                   │                            │
                   └────────────────────────────┘
```

---

## Data Flow: User Signup

```
User Browser
    │
    ├─→ Fill Signup Form
    │   • Email: supplier@company.com
    │   • Password: Test123456
    │   • Role: supplier
    │   • Business Name: ABC Company
    │
    ├─→ Send POST /api/auth/signup
    │   {
    │     "email": "supplier@company.com",
    │     "password": "Test123456",
    │     "confirmPassword": "Test123456",
    │     "role": "supplier",
    │     "businessName": "ABC Company"
    │   }
    │
    └─→ Express Backend Receives Request
        │
        ├─→ CORS Middleware
        │   Check if origin is allowed ✓
        │
        ├─→ JSON Parser
        │   Convert body to JSON ✓
        │
        ├─→ Route Handler: /api/auth/signup
        │   │
        │   ├─→ Validate Input
        │   │   • Email format ✓
        │   │   • Password length ✓
        │   │   • Passwords match ✓
        │   │
        │   ├─→ Check Duplicate Email
        │   │   Query MongoDB → No duplicate ✓
        │   │
        │   ├─→ Hash Password
        │   │   bcryptjs.hash(password, salt)
        │   │   Original:  Test123456
        │   │   Hashed:    $2a$10$xY7z9k8...
        │   │
        │   ├─→ Create User Object
        │   │   {
        │   │     email: "supplier@company.com",
        │   │     password: "$2a$10$xY7z9k8...",
        │   │     role: "supplier",
        │   │     businessName: "ABC Company",
        │   │     status: "pending",
        │   │     createdAt: <timestamp>
        │   │   }
        │   │
        │   ├─→ Save to MongoDB
        │   │   db.users.insertOne(user)
        │   │   Returns _id: 507f1f77bcf86cd799439011
        │   │
        │   ├─→ Create JWT Token
        │   │   jwt.sign({
        │   │     user: { id, role, email }
        │   │   }, JWT_SECRET, { expiresIn: '24h' })
        │   │
        │   └─→ Return Response (201 Created)
        │       {
        │         "msg": "Signup successful!",
        │         "token": "eyJhbGciOiJIUzI1NiIs...",
        │         "user": {
        │           "id": "507f1f77bcf86cd799439011",
        │           "role": "supplier",
        │           "email": "supplier@company.com",
        │           "status": "pending"
        │         }
        │       }
        │
    └─→ Frontend Receives Response
        │
        ├─→ Store Token
        │   SharedPreferences.setString('token', token)
        │
        ├─→ Show Success Message
        │   "Account pending admin approval"
        │
        └─→ Display Admin Login Option
            Allow user to switch to admin to approve
```

---

## Data Flow: User Login

```
User Browser
    │
    ├─→ Enter Credentials
    │   • Email: supplier@company.com
    │   • Password: Test123456
    │
    ├─→ Send POST /api/auth/login
    │   {
    │     "email": "supplier@company.com",
    │     "password": "Test123456"
    │   }
    │
    └─→ Express Backend
        │
        ├─→ Find User in MongoDB
        │   db.users.findOne({ email: "supplier@company.com" })
        │   Returns user object with hashed password
        │
        ├─→ Validate Password
        │   bcrypt.compare(
        │     "Test123456",                    // input
        │     "$2a$10$xY7z9k8..."             // stored hash
        │   )
        │   Returns: true ✓
        │
        ├─→ Check User Status
        │   status === "approved" ? 
        │   For supplier: status must be "approved"
        │   (Admin only: auto-approved)
        │
        ├─→ Update Last Login
        │   user.lastLogin = new Date()
        │   db.users.updateOne({ _id }, user)
        │
        ├─→ Create JWT Token
        │   jwt.sign(
        │     { user: { id, role, email } },
        │     JWT_SECRET,
        │     { expiresIn: '24h' }
        │   )
        │   Token: eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...
        │
        └─→ Return Response (200 OK)
            {
              "msg": "Welcome John Doe",
              "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
              "user": {
                "id": "507f1f77bcf86cd799439011",
                "role": "supplier",
                "email": "supplier@company.com",
                "businessName": "ABC Company",
                "status": "approved"
              }
            }
    │
    └─→ Frontend Receives
        │
        ├─→ Store Token
        │   SharedPreferences.setString('token', token)
        │
        ├─→ Store User Info
        │   SharedPreferences.setString('user', jsonEncode(user))
        │
        ├─→ Navigate to Dashboard
        │   Push SupplierDashboard(userData: user)
        │
        └─→ Add Token to All Requests
            Header: x-auth-token: eyJhbGciOiJIUzI1NiI...
```

---

## Protected Route Access

```
Frontend Request (Any Protected Route)
    │
    ├─→ Add Token to Header
    │   Request Headers:
    │   {
    │     "Content-Type": "application/json",
    │     "x-auth-token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9..."
    │   }
    │
    ├─→ Example: GET /api/auth/me
    │
    └─→ Express Backend
        │
        ├─→ Auth Middleware
        │   │
        │   ├─→ Extract Token from Header
        │   │   const token = req.header('x-auth-token')
        │   │
        │   ├─→ Verify Token
        │   │   jwt.verify(
        │   │     token,
        │   │     JWT_SECRET
        │   │   )
        │   │   Returns: { user: { id, role, email } }
        │   │
        │   ├─→ Extract User Info
        │   │   req.user = decoded.user
        │   │
        │   ├─→ Call next() Middleware
        │   │   Continue to route handler
        │   │
        │   └─→ (If error) Return 401 Unauthorized
        │       Cannot proceed
        │
        ├─→ Route Handler: GET /api/auth/me
        │   │
        │   ├─→ Access user from req.user
        │   │   const userId = req.user.id
        │   │
        │   ├─→ Query Database
        │   │   db.users.findById(userId)
        │   │
        │   ├─→ Remove Sensitive Data
        │   │   Delete password from response
        │   │
        │   └─→ Return User Profile (200)
        │       {
        │         "_id": "507f1f77bcf86cd799439011",
        │         "email": "supplier@company.com",
        │         "role": "supplier",
        │         "businessName": "ABC Company",
        │         "status": "approved",
        │         "createdAt": "2024-01-26T10:00:00Z"
        │       }
        │
        └─→ Frontend Receives Profile
            Update UI with user data
```

---

## Role-Based Access Control

```
┌─────────────────────────────────────────────────────────┐
│              RBAC (Role-Based Access Control)           │
└─────────────────────────────────────────────────────────┘

ADMIN Role:
  ✅ Can signup (auto-approved)
  ✅ Can login immediately
  ✅ Access /api/admin/pending
  ✅ Access /api/admin/approve/:id
  ✅ Access /api/admin/reject/:id
  ✅ Access /api/admin/stats/dashboard
  ✅ View all users
  ❌ Cannot access supplier routes

SUPPLIER Role:
  ✅ Can signup (status: pending)
  ❌ Cannot login until approved
  ✅ After approval: full access
  ✅ Access /api/supplier/profile
  ✅ Access /api/auth/profile (update own)
  ❌ Cannot access /api/admin routes
  ❌ Cannot approve other users

CONSUMER Role:
  ✅ Can signup (status: pending)
  ❌ Cannot login until approved
  ✅ After approval: browse products
  ✅ After approval: create RFQs
  ❌ Cannot manage products
  ❌ Cannot access admin routes

INVESTOR Role:
  ✅ Can signup (status: pending)
  ❌ Cannot login until approved
  ✅ After approval: view suppliers
  ✅ After approval: invest
  ❌ Cannot manage operations
  ❌ Cannot access admin routes

Middleware Check:
  if (req.user.role !== 'admin') {
    return res.status(403).json({ msg: 'Forbidden' })
  }
```

---

## Deployment Architecture

```
┌────────────────────────────────────────────────────────────┐
│              PRODUCTION DEPLOYMENT                        │
└────────────────────────────────────────────────────────────┘

                    ┌─────────────────┐
                    │  Users/Browsers │
                    │   (Internet)    │
                    └────────┬────────┘
                             │
                    ┌────────▼────────┐
                    │  CDN / Reverse  │
                    │   Proxy (Nginx) │
                    │  https://ospera │
                    └────────┬────────┘
                             │
        ┌────────────────────┼────────────────────┐
        │                    │                    │
   ┌────▼────┐           ┌───▼────┐         ┌───▼────┐
   │Frontend  │           │Backend │         │Backend  │
   │Server 1  │           │Server 1│         │Server 2 │
   │(Firebase)│           │(AWS)   │         │(AWS)    │
   │ospera.app│           │:5000   │         │:5000    │
   └──────────┘           └────┬───┘         └────┬────┘
                               │                  │
                               └──────────┬───────┘
                                          │
                              ┌───────────▼──────────┐
                              │  Load Balancer       │
                              │  Distribute traffic  │
                              └───────────┬──────────┘
                                          │
                                    ┌─────▼─────┐
                                    │ MongoDB    │
                                    │ Atlas      │
                                    │ (Cloud DB) │
                                    └────────────┘
```

---

**Architecture Diagram Created:** January 26, 2026
**Last Updated:** January 26, 2026
**Status:** ✅ Complete & Documented
