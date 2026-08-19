# OSPERA Backend - Complete Setup Guide

## ✅ Backend Features
- ✅ Express.js Server
- ✅ MongoDB Atlas Integration
- ✅ JWT Authentication
- ✅ User Roles (Admin, Supplier, Consumer, Investor)
- ✅ Password Hashing (bcryptjs)
- ✅ CORS Configuration
- ✅ Error Handling
- ✅ Input Validation

---

## 📦 Installation & Setup

### 1️⃣ **Install Dependencies**
```bash
cd backend
npm install
```

### 2️⃣ **Configure MongoDB Atlas**

#### Create a MongoDB Atlas Cluster:
1. Go to [MongoDB Atlas](https://www.mongodb.com/cloud/atlas)
2. Sign up or log in
3. Create a new cluster (Free tier is fine for development)
4. Create a database user with credentials
5. Whitelist your IP address
6. Get your connection string

#### Example Connection String:
```
mongodb+srv://username:password@cluster-name.mongodb.net/database-name?retryWrites=true&w=majority
```

### 3️⃣ **Configure Environment Variables**

Update `.env` file:
```env
# MongoDB Atlas Connection String
MONGO_URI=mongodb+srv://username:password@cluster-name.mongodb.net/ospera_db

# JWT Secret (Keep this secure!)
JWT_SECRET=your_super_secret_jwt_key_here

# Server Port
PORT=5000

# Environment
NODE_ENV=development
```

---

## 🚀 Running the Server

### Development Mode (with auto-reload):
```bash
npm run dev
```

### Production Mode:
```bash
npm start
```

You should see:
```
╔════════════════════════════════════════╗
║   🚀 OSPERA Backend Server Running    ║
║   Port: 5000                           ║
║   Environment: development             ║
╚════════════════════════════════════════╝
```

---

## 📡 API Endpoints

### **Authentication Routes** (`/api/auth`)

#### 1. **Signup**
```http
POST /api/auth/signup
Content-Type: application/json

{
  "role": "supplier",
  "email": "supplier@example.com",
  "password": "password123",
  "confirmPassword": "password123",
  "businessName": "My Trading Company",
  "authorizedPerson": "John Doe",
  "phoneNumber": "03001234567"
}
```

**Response (201):**
```json
{
  "msg": "Signup successful! Your account is pending admin approval.",
  "token": "jwt_token_here",
  "user": {
    "id": "user_id",
    "role": "supplier",
    "email": "supplier@example.com",
    "name": "John Doe",
    "status": "pending"
  }
}
```

#### 2. **Login**
```http
POST /api/auth/login
Content-Type: application/json

{
  "email": "supplier@example.com",
  "password": "password123"
}
```

**Response (200):**
```json
{
  "msg": "Welcome John Doe",
  "token": "jwt_token_here",
  "user": {
    "id": "user_id",
    "role": "supplier",
    "email": "supplier@example.com",
    "name": "John Doe",
    "businessName": "My Trading Company",
    "status": "approved"
  }
}
```

#### 3. **Get Current User**
```http
GET /api/auth/me
Authorization: x-auth-token: jwt_token_here
```

#### 4. **Update Profile**
```http
PUT /api/auth/profile
Authorization: x-auth-token: jwt_token_here
Content-Type: application/json

{
  "businessName": "Updated Company Name",
  "phoneNumber": "03009876543",
  "website": "https://example.com"
}
```

---

### **Admin Routes** (`/api/admin`)

#### 1. **Get All Pending Users**
```http
GET /api/admin/pending
Authorization: x-auth-token: jwt_token_here
```

#### 2. **Approve User**
```http
POST /api/admin/approve/:userId
Authorization: x-auth-token: jwt_token_here
```

#### 3. **Reject User**
```http
POST /api/admin/reject/:userId
Authorization: x-auth-token: jwt_token_here
```

#### 4. **Get Admin Dashboard Stats**
```http
GET /api/admin/stats/dashboard
Authorization: x-auth-token: jwt_token_here
```

**Response:**
```json
{
  "totalUsers": 10,
  "pendingUsers": 2,
  "approvedUsers": 7,
  "rejectedUsers": 1,
  "byRole": {
    "suppliers": 5,
    "consumers": 3,
    "investors": 2
  }
}
```

---

### **Supplier Routes** (`/api/supplier`)

#### 1. **Get Supplier Profile**
```http
GET /api/supplier/profile
Authorization: x-auth-token: jwt_token_here
```

#### 2. **Get All Suppliers** (Admin only)
```http
GET /api/supplier
Authorization: x-auth-token: jwt_token_here
```

#### 3. **Get Supplier by ID**
```http
GET /api/supplier/:supplierId
Authorization: x-auth-token: jwt_token_here
```

---

## 🧪 Testing the Backend

### Using Postman or Insomnia:

1. **Start the server:**
   ```bash
   npm run dev
   ```

2. **Test Signup:**
   - POST `http://localhost:5000/api/auth/signup`
   - Body (JSON):
   ```json
   {
     "role": "supplier",
     "email": "test@example.com",
     "password": "test123",
     "confirmPassword": "test123",
     "businessName": "Test Company",
     "authorizedPerson": "Test User"
   }
   ```

3. **Test Login:**
   - POST `http://localhost:5000/api/auth/login`
   - Body (JSON):
   ```json
   {
     "email": "test@example.com",
     "password": "test123"
   }
   ```

4. **Copy the token** from the response
5. **Use the token** in headers:
   ```
   x-auth-token: your_jwt_token_here
   ```

---

## 📁 Project Structure

```
backend/
├── config/
│   └── db.js                 # MongoDB connection
├── models/
│   └── User.js              # User schema
├── middleware/
│   └── auth.js              # JWT authentication
├── routes/
│   ├── auth.js              # Authentication endpoints
│   ├── admin.js             # Admin endpoints
│   └── supplier.js          # Supplier endpoints
├── .env                      # Environment variables
├── .gitignore               # Git ignore file
├── package.json             # Dependencies
└── server.js                # Main server file
```

---

## 🔐 Security Notes

1. **Never commit `.env` file** - Already in `.gitignore`
2. **Use strong JWT_SECRET** - Change it in production
3. **Enable IP Whitelisting** - In MongoDB Atlas
4. **Use HTTPS** - In production
5. **Validate all inputs** - Already done in routes
6. **Hash passwords** - Using bcryptjs (automatic)

---

## 🛠️ Environment-Specific Setup

### For Local Development:
```env
NODE_ENV=development
PORT=5000
```

### For Production:
```env
NODE_ENV=production
PORT=5000
```

---

## 📝 Common Issues & Solutions

### Issue: `MONGO_URI not found`
**Solution:** Make sure `.env` file exists in backend folder with `MONGO_URI` set

### Issue: `MongoDB Connection Error`
**Solution:** 
- Check MongoDB Atlas cluster is running
- Verify IP is whitelisted
- Check connection string is correct
- Verify username/password

### Issue: `Port already in use`
**Solution:** 
```bash
# Kill process on port 5000
# Windows:
netstat -ano | findstr :5000
taskkill /PID <PID> /F

# macOS/Linux:
lsof -ti:5000 | xargs kill -9
```

### Issue: `CORS Error from Flutter`
**Solution:** Make sure CORS is configured in `server.js` with correct origins

---

## ✅ Verification Checklist

- [ ] MongoDB Atlas account created
- [ ] Database user created with credentials
- [ ] IP whitelisted in MongoDB Atlas
- [ ] `.env` file configured with MongoDB URI
- [ ] `npm install` completed
- [ ] Backend server starts without errors
- [ ] Can signup a new user
- [ ] Can login with created user
- [ ] JWT token received and valid
- [ ] Can access protected routes with token

---

## 🚀 Quick Start Commands

```bash
# 1. Install dependencies
npm install

# 2. Start development server
npm run dev

# 3. Server will run on http://localhost:5000

# 4. Test health endpoint
curl http://localhost:5000/api/health
```

---

## 📞 Support

If you encounter issues:
1. Check the error message in terminal
2. Verify `.env` configuration
3. Check MongoDB Atlas connection
4. Review API documentation above
5. Check CORS configuration for Flutter

---

**Happy coding! 🎉**
