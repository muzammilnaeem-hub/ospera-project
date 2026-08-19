# 🔧 Flutter Web Chrome Display Fix

## ❌ Problem
- `flutter run -d chrome --web-port=5001` starts but shows blank screen
- localhost:5001 in address bar but no UI displays
- MongoDB connects successfully

## ✅ Solution: Follow These Steps

### Step 1: Clean Build
```bash
cd frontend
flutter clean
rm -rf build/
flutter pub get
```

### Step 2: Update .env for Web
The `.env` file must be in the `frontend/` directory (same level as pubspec.yaml):

**File: `frontend/.env`**
```env
API_BASE_URL=http://localhost:5000
```

### Step 3: Verify pubspec.yaml
Ensure `flutter_dotenv` is properly configured in `pubspec.yaml`:

```yaml
dependencies:
  flutter:
    sdk: flutter
  flutter_dotenv: ^5.0.2
  http: ^1.6.0
  shared_preferences: ^2.0.15
```

Add the assets section:
```yaml
flutter:
  uses-material-design: true
  assets:
    - .env
```

### Step 4: Update main.dart
Ensure error handling for dotenv:

```dart
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  try {
    await dotenv.load(fileName: '.env');
  } catch (e) {
    print('Warning: Could not load .env file: $e');
    // Continue anyway - use default values
  }
  
  runApp(const OsperaApp());
}
```

### Step 5: Start Backend
```bash
cd backend
npm start
# Verify: http://localhost:5000/api/health should show {"status":"OK"}
```

### Step 6: Run Flutter Web
```bash
cd frontend
flutter run -d chrome --web-port=5001
```

---

## 🔍 Troubleshooting Checklist

### Check Backend is Running
```bash
# In another terminal
curl http://localhost:5000/api/health
```
Expected response: `{"status":"OK"}`

### Check Browser Console
1. Open Chrome
2. Press `F12` (Developer Tools)
3. Go to "Console" tab
4. Look for error messages
5. Screenshot the errors

### Check Flutter Console
1. Look at terminal where you ran `flutter run -d chrome`
2. Check for error messages
3. Look for successful initialization

### Verify File Locations
```
frontend/
├── lib/
│   └── main.dart          ← Should have try-catch for dotenv
├── .env                   ← Must be here
├── pubspec.yaml           ← Should list .env in assets
└── ...
```

---

## 📝 Common Issues & Fixes

### Issue 1: "The .env file could not be found"
**Fix**: Make sure `.env` is in the `frontend/` directory

### Issue 2: Blank white screen
**Fix**: 
1. Run `flutter clean`
2. Delete `build/` folder
3. Run `flutter pub get`
4. Run `flutter run -d chrome --web-port=5001` again

### Issue 3: "localhost:5001 refused to connect"
**Fix**: 
1. Check if another app is using port 5001
2. Use different port: `flutter run -d chrome --web-port=5002`
3. Or kill existing process using port 5001

### Issue 4: CORS errors
**Fix**: Backend must have CORS enabled (it does in server.js)

### Issue 5: 404 errors for API calls
**Fix**: 
1. Verify backend is running on port 5000
2. Check API_BASE_URL in .env is `http://localhost:5000`

---

## 🚀 Working Setup Verification

### Terminal 1: Backend
```bash
cd backend
npm start
```
**Expected output:**
```
✅ MongoDB Connected: cluster0.mongodb.net
🚀 OSPERA Backend Server Running
Port: 5000
```

### Terminal 2: Frontend
```bash
cd frontend
flutter run -d chrome --web-port=5001
```
**Expected output:**
```
Launching lib/main.dart on Chrome in debug mode...
...
Launching Chrome...
✓ Built build/web
Chrome is starting, please wait...
```

### Terminal 3 (Optional): Test API
```bash
curl http://localhost:5000/api/health
```
**Expected output:**
```json
{"status":"OK","message":"Server is running"}
```

---

## 📋 Step-by-Step Recovery

If still having issues, follow this complete recovery:

### 1. Terminal 1 - Backend Setup
```bash
cd backend
npm install
npm start
```
Wait for MongoDB connected message.

### 2. Terminal 2 - Frontend Clean
```bash
cd frontend
flutter clean
rm -rf build/ web/
flutter pub get
```

### 3. Verify Files
Check these files exist and are correct:
- `frontend/.env` (should contain `API_BASE_URL=http://localhost:5000`)
- `frontend/lib/main.dart` (should have try-catch for dotenv)
- `frontend/pubspec.yaml` (should list flutter_dotenv)

### 4. Run Flutter
```bash
cd frontend
flutter run -d chrome --web-port=5001
```

### 5. Open Browser Console
- Press F12
- Go to Console tab
- Check for errors
- Share errors if still not working

---

## 🔗 File Locations Reference

```
OSPERA_APP/ospera_app_final/
├── backend/
│   ├── .env                 ← MongoDB URI here
│   ├── server.js            ← Backend server
│   └── package.json
│
└── frontend/
    ├── .env                 ← API_BASE_URL here (IMPORTANT!)
    ├── lib/
    │   ├── main.dart        ← Updated with error handling
    │   ├── constants.dart   ← Contains baseUrl
    │   └── screens/
    ├── web/
    │   └── index.html       ← Web entry point
    ├── pubspec.yaml         ← Dependencies
    └── build/               ← Generated (can delete)
```

---

## ✅ Expected Result

Once fixed, you should see:
1. Chrome opens automatically
2. Splash screen appears
3. Can see login form
4. Can select role
5. Can login
6. Can see admin panel (if admin)
7. No errors in console

---

## 📞 If Still Not Working

Check:
1. **Backend running?** → `curl http://localhost:5000/api/health`
2. **Port 5001 available?** → Try port 5002 instead
3. **.env exists?** → Check `frontend/.env` exists
4. **Browser console errors?** → Press F12 and check
5. **Flutter console errors?** → Check terminal output
6. **Flutter version?** → Run `flutter --version`

---

## 🎯 Quick Commands

```bash
# Full reset and restart
cd frontend && flutter clean && rm -rf build/ web/ && flutter pub get && flutter run -d chrome --web-port=5001

# Check backend health
curl http://localhost:5000/api/health

# Check ports in use (Windows)
netstat -ano | findstr :5001
netstat -ano | findstr :5000

# Kill process on port (Windows)
taskkill /PID <PID> /F
```

---

**Last Updated**: January 26, 2026  
**Status**: Troubleshooting Guide  
**Version**: 1.0
