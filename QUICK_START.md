# ⚡ QUICK START REFERENCE

## 🚀 START YOUR FULL STACK APP IN 30 SECONDS

### Terminal 1: Start Backend
```bash
cd backend
npm run dev
```
**Expected Output:**
```
╔════════════════════════════════════════╗
║   🚀 OSPERA Backend Server Running    ║
║   Port: 5000                           ║
╚════════════════════════════════════════╝
```

### Terminal 2: Start Frontend
```bash
cd frontend
flutter run -d chrome
```
**Expected Output:**
```
Launching lib\main.dart on Chrome in debug mode...
The Flutter DevTools debugger is available at: http://127.0.0.1:9102
```

---

## 📱 TESTING THE APP

### Option 1: Test Login Flow
1. App opens → Splash screen
2. Select "Supplier" role
3. Fill signup form:
   - Email: `test@example.com`
   - Password: `Test123456`
   - Business Name: `Test Company`
4. Click "Signup"
5. Message: "Account pending admin approval"
6. Open another tab, select "Admin" role
7. Login with admin credentials
8. Approve the supplier
9. Go back to supplier tab
10. Try to login with supplier email
11. Should see: "Supplier Dashboard" ✅

### Option 2: Quick API Test
```bash
# In another terminal
curl http://localhost:5000/api/health
```

**Response:**
```json
{"status":"OK","message":"Server is running"}
```

---

## 🔧 QUICK REFERENCE - COMMONLY USED COMMANDS

### Backend Commands
```bash
# Start development server
npm run dev

# Start production server
npm start

# Test backend APIs
node test-backend.js

# Install dependencies
npm install

# Run linter
npm run lint
```

### Frontend Commands
```bash
# Run on Chrome
flutter run -d chrome

# Run on Windows desktop
flutter run -d windows

# Build for web
flutter build web

# Clean build
flutter clean
```

---

## 📡 API QUICK REFERENCE

| Operation | Endpoint | Method | Auth Required |
|-----------|----------|--------|---------------|
| Signup | `/api/auth/signup` | POST | ❌ |
| Login | `/api/auth/login` | POST | ❌ |
| Get Profile | `/api/auth/me` | GET | ✅ |
| Update Profile | `/api/auth/profile` | PUT | ✅ |
| Pending Users | `/api/admin/pending` | GET | ✅ (Admin) |
| Approve User | `/api/admin/approve/:id` | POST | ✅ (Admin) |
| Reject User | `/api/admin/reject/:id` | POST | ✅ (Admin) |
| Dashboard Stats | `/api/admin/stats/dashboard` | GET | ✅ (Admin) |

---

## 🔑 KEY ENDPOINTS TO TEST

### 1. Health Check
```bash
curl http://localhost:5000/api/health
```

### 2. Signup
```bash
curl -X POST http://localhost:5000/api/auth/signup \
  -H "Content-Type: application/json" \
  -d '{
    "role": "supplier",
    "email": "supplier@test.com",
    "password": "Test123456",
    "confirmPassword": "Test123456",
    "businessName": "Test Company",
    "authorizedPerson": "Test User"
  }'
```

### 3. Login (after approved)
```bash
curl -X POST http://localhost:5000/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{
    "email": "supplier@test.com",
    "password": "Test123456"
  }'
```

### 4. Get Current User (use token from login)
```bash
curl http://localhost:5000/api/auth/me \
  -H "x-auth-token: <paste_token_here>"
```

---

## ⚙️ ENVIRONMENT SETUP

### Current .env (Already Configured)
```env
MONGO_URI=mongodb+srv://bsse2280174_db_user:1wKE1ztMNNWEyqoP@cluster0.mongodb.net/ospera_db
JWT_SECRET=ospera_jwt_secret_key_2024_secure
PORT=5000
NODE_ENV=development
```

### To Use Your Own MongoDB:
1. Create MongoDB Atlas account (free)
2. Get connection string
3. Edit `.env` and update `MONGO_URI`
4. Restart backend: `npm run dev`

---

## 🎯 TEST USERS

### Admin (Auto-Approved)
```
Email: admin@ospera.com
Password: Admin123456
```

### Supplier (Needs Approval)
```
Email: supplier@ospera.com
Password: Supplier123456
```

---

## 📊 DATABASE EXPLORER

### View Data in MongoDB Atlas:
1. Go to https://cloud.mongodb.com
2. Login
3. Click "Database" → "Collections"
4. Select "ospera_db" → "users"
5. See all users and their data

---

## 🐛 QUICK TROUBLESHOOTING

### Backend won't start?
```bash
# Kill process on port 5000
netstat -ano | findstr :5000
taskkill /PID <PID> /F

# Try again
npm run dev
```

### Can't login?
- Check if status is "approved" in MongoDB
- Use Admin dashboard to approve user
- Check password is correct
- Check email is correct

### Frontend can't reach backend?
- Make sure backend is running on port 5000
- Check CORS is enabled (it is by default)
- Try health check: `curl http://localhost:5000/api/health`

### MongoDB not connecting?
- Check connection string in .env
- Verify IP is whitelisted
- Check username/password
- Wait for cluster to be ready (first time: 3-5 min)

---

## 📱 FRONTEND FEATURES READY

✅ Splash Screen
✅ Role Selection (Admin, Supplier, Consumer, Investor)
✅ Login/Signup
✅ Supplier Dashboard:
  - ✅ Home (Welcome + OSPERA branding)
  - ✅ View Products (Edit/Delete)
  - ✅ Add Products (Upload image)
  - ✅ View RFQs (Accept/Reject)
  - ✅ Orders (Expandable details)
  - ✅ Track Orders (Visual timeline)
✅ Admin Dashboard (Approve/Reject users)
✅ JWT Authentication
✅ Dark Theme UI

---

## 🔗 IMPORTANT LINKS

- **MongoDB Atlas:** https://cloud.mongodb.com
- **Flutter Docs:** https://flutter.dev/docs
- **Express.js Docs:** https://expressjs.com
- **JWT.io:** https://jwt.io
- **Postman:** https://www.postman.com/

---

## 📝 FILE LOCATIONS

```
/backend/
  ├─ .env (Configuration)
  ├─ server.js (Main server)
  ├─ package.json (Dependencies)
  ├─ BACKEND_SETUP.md (Full guide)
  ├─ README_COMPLETE_SETUP.md (Setup)
  └─ ENV_SETUP.md (Environment)

/frontend/
  ├─ lib/main.dart (Entry point)
  ├─ lib/screens/ (All screens)
  └─ pubspec.yaml (Dependencies)
```

---

## ✅ VERIFICATION

Run these to verify everything works:

```bash
# 1. Backend health
curl http://localhost:5000/api/health

# 2. Frontend loads
# Check Chrome - should see Splash screen

# 3. Signup works
# Use the curl command above

# 4. Login works
# After approval, login should return token

# 5. Dashboard appears
# Select supplier role, login, see dashboard
```

---

## 🚀 YOU'RE ALL SET!

Backend: ✅ Running on localhost:5000
Frontend: ✅ Running on Chrome
API: ✅ Ready for testing
Database: ✅ Configured

**Start building! 🎉**

---

## 💡 QUICK TIPS

1. **Keep both terminals open** - One for backend, one for frontend
2. **Watch terminal errors** - They tell you what's wrong
3. **Use Postman for API testing** - Easier than curl
4. **Clear browser cache** - If frontend won't update
5. **Check .env file** - Most issues are from bad configuration
6. **MongoDB takes time** - First cluster creation: 3-5 minutes

---

**Last checked:** January 26, 2026
**Status:** ✅ All systems operational
