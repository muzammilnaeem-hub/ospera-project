# 🚀 Flutter Web - Quick Start Guide (Chrome)

## ⚡ Super Quick Fix (30 seconds)

### If blank screen issue, do this:

**Step 1: In frontend folder**
```bash
cd frontend
flutter clean && flutter pub get
```

**Step 2: Run it**
```bash
flutter run -d chrome --web-port=5001
```

**Done!** Should see the UI now.

---

## 🔧 If Still Blank - Detailed Fix

### 1. Check Backend Running
Open new terminal:
```bash
cd backend
npm start
```
Wait for: `✅ MongoDB Connected`

### 2. Check .env File
Make sure `frontend/.env` has:
```env
API_BASE_URL=http://localhost:5000
```

### 3. Clean & Rebuild
```bash
cd frontend
flutter clean
rm -rf build web/build
flutter pub get
flutter run -d chrome --web-port=5001
```

### 4. Open Browser Console
- Press `F12` in Chrome
- Go to **Console** tab
- Check for red error messages
- Take screenshot and share

---

## 📋 Checklist

- [ ] Backend running on port 5000? (`curl http://localhost:5000/api/health`)
- [ ] `.env` file in `frontend/` folder?
- [ ] `.env` contains `API_BASE_URL=http://localhost:5000`?
- [ ] Ran `flutter clean`?
- [ ] Ran `flutter pub get`?
- [ ] Port 5001 is free? (Or use `--web-port=5002`)
- [ ] No errors in Chrome console (F12)?

---

## 🎯 Expected Flow

1. Terminal shows: `Chrome is starting...`
2. Chrome auto-opens to `localhost:5001`
3. Splash screen appears
4. Login screen loads
5. You can interact with app

---

## 🐛 Common Errors & Fixes

### Error: "Instance of NotInitializedError"
**Fix**: Already fixed in main.dart ✓

### Error: "Cannot GET /"
**Fix**: This means Flutter server isn't responding
- Kill all Flutter processes
- Run `flutter clean` again
- Run `flutter run -d chrome --web-port=5001`

### Error: "Connection refused" 
**Fix**: Backend not running
- Check backend terminal: `npm start`
- Verify no MongoDB connection errors

### Error: "CORS error"
**Fix**: CORS already enabled in backend
- Restart backend: `npm start`
- Clear browser cache (Ctrl+Shift+Del)

### Error: "Port 5001 already in use"
**Fix**: Use different port
```bash
flutter run -d chrome --web-port=5002
```

---

## 🤖 Automated Fix Script

For Windows, use the batch script:
```bash
cd frontend
FLUTTER_WEB_FIX.bat
```

This script automatically:
1. Checks .env file
2. Runs flutter clean
3. Removes build artifacts
4. Gets dependencies
5. Checks backend
6. Starts Flutter web

---

## 📱 File Structure

```
frontend/
├── .env                    ← MUST HAVE: API_BASE_URL=http://localhost:5000
├── lib/
│   ├── main.dart          ← Already has error handling
│   ├── constants.dart     ← Has baseUrl constant
│   └── screens/
├── web/
│   └── index.html         ← Web entry point
├── pubspec.yaml           ← Dependencies
└── FLUTTER_WEB_FIX.bat    ← Run this if issues
```

---

## ✅ Verify Setup Works

### Test 1: Backend Health
```bash
curl http://localhost:5000/api/health
```
**Response should be:** `{"status":"OK","message":"Server is running"}`

### Test 2: Frontend Loads
```bash
cd frontend
flutter run -d chrome --web-port=5001
```
**Should show:** Chrome auto-opens and displays UI

### Test 3: Login Works
1. See login screen
2. Enter email: `admin@ospera.com`
3. Enter password: `Admin@123`
4. Should show 2FA screen

---

## 🎨 Troubleshooting in Chrome

### Step 1: Open DevTools
Press `F12` or right-click → "Inspect"

### Step 2: Check Console
- Click "Console" tab
- Look for red errors
- Red "X" icons mean errors

### Step 3: Check Network
- Click "Network" tab
- Refresh page
- Look for failed requests (red)
- Check API calls to localhost:5000

### Step 4: Check Application
- Click "Application" tab
- Check "Local Storage"
- Should see stored data if logged in

---

## 💡 Pro Tips

### Tip 1: Use Web Inspector
In Flutter, use `flutter run -d chrome` without port to get interactive debugging

### Tip 2: Hot Reload
- Make code changes
- Press `r` in terminal for hot reload
- Changes appear instantly (usually)

### Tip 3: Check Flutter Version
```bash
flutter --version
```
Should be 3.x or higher

### Tip 4: Restart Everything Fresh
```bash
# Terminal 1
cd backend && npm start

# Terminal 2
cd frontend
flutter clean
flutter pub get
flutter run -d chrome --web-port=5001
```

---

## 🆘 Still Not Working?

### Gather This Info:
1. Screenshot of Chrome (blank screen)
2. Screenshot of Chrome Console (F12)
3. Screenshot of terminal errors
4. Run `flutter doctor -v` output
5. Backend logs (terminal where npm start runs)

### Then Share:
1. The error messages
2. The above info
3. URL bar shows: `localhost:5001`
4. What happens when page loads

---

## 🔄 Complete Recovery Procedure

If all else fails, start from scratch:

```bash
# 1. Stop all running processes
# Close all terminals

# 2. Clean everything
cd frontend
flutter clean
rm -rf build web/build .dart_tool

# 3. Fresh dependencies
flutter pub get
flutter pub upgrade

# 4. Terminal 1: Start backend
cd backend
npm install
npm start
# Wait for MongoDB Connected message

# 5. Terminal 2: Start frontend
cd frontend
flutter run -d chrome --web-port=5001
# Wait for Chrome to auto-open

# 6. Should see UI now!
```

---

## 🎯 Success Indicators

✅ Terminal shows: `Flutter web app is running at http://localhost:5001`  
✅ Chrome auto-opens  
✅ Splash screen appears  
✅ Login screen loads  
✅ No errors in console  
✅ API calls succeed (check Network tab)  

---

## 📞 Quick Help

**How to check if backend is running?**
```bash
curl http://localhost:5000/api/health
```

**How to check if port is free?**
```bash
netstat -ano | findstr :5001
```

**How to free up port?**
```bash
taskkill /PID <PID> /F
```

**How to use different port?**
```bash
flutter run -d chrome --web-port=5002
```

**How to see detailed Flutter output?**
```bash
flutter run -d chrome -v
```

---

## 📊 Expected Console Output

### Backend Terminal
```
✅ MongoDB Connected: cluster0.mongodb.net
🚀 OSPERA Backend Server Running
Port: 5000
```

### Frontend Terminal
```
Launching lib/main.dart on Chrome...
Chrome is starting, please wait...
✓ Built build/web
...compilation successful...
Flutter web development server started...
The web app is running at: http://localhost:5001
```

### Chrome Console (F12)
Should be mostly clean, maybe one or two info messages but NO RED ERRORS

---

**Last Updated**: January 26, 2026  
**Status**: Ready to Use  
**Version**: 1.0 Final
