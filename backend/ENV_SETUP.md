# OSPERA Backend - Environment Setup Examples

## 🔐 SECURE MONGODB ATLAS SETUP

### Option 1: Quick Start (Using Provided Credentials)

If you want to use the pre-configured MongoDB:

```env
MONGO_URI=mongodb+srv://bsse2280174_db_user:1wKE1ztMNNWEyqoP@cluster0.mongodb.net/ospera_db?retryWrites=true&w=majority
JWT_SECRET=ospera_jwt_secret_key_2024_secure
PORT=5000
NODE_ENV=development
```

**Note:** This is a shared development database. For production, create your own.

---

### Option 2: Create Your Own MongoDB Atlas Cluster (RECOMMENDED)

#### Step-by-Step:

1. **Go to MongoDB Atlas**
   - URL: https://www.mongodb.com/cloud/atlas
   - Sign up (free account)

2. **Create Organization**
   - Click "Create an organization"
   - Name: OSPERA
   - Organization Role: Owner

3. **Create Project**
   - Click "Create a project"
   - Project Name: OSPERA_Development

4. **Create Cluster**
   - Click "Build a Database"
   - Choose: **M0 (Free tier)**
   - Cloud Provider: AWS / Google Cloud / Azure (your choice)
   - Region: Select closest to you
   - Click "Create"
   - Wait 3-5 minutes...

5. **Create Database User**
   - Click "Database Access" (left sidebar)
   - Click "Add New Database User"
   - Authentication Method: "Password"
   - Username: `ospera_user`
   - Password: Generate secure (copy it!)
   - Database User Privileges: "Atlas Admin"
   - Click "Add User"

6. **Whitelist IP Address**
   - Click "Network Access" (left sidebar)
   - Click "Add IP Address"
   - Choose: "Add Current IP Address"
   - Click "Confirm"

7. **Get Connection String**
   - Click "Databases" (left sidebar)
   - Click "Connect" on your cluster
   - Choose "Connect your application"
   - Select: "Node.js" & "4.0 or later"
   - Copy the connection string:
     ```
     mongodb+srv://ospera_user:<password>@cluster0.mongodb.net/ospera_db?retryWrites=true&w=majority
     ```

8. **Update .env File**
   - Edit `backend/.env`
   - Replace password in string
   - Final .env:
     ```env
     MONGO_URI=mongodb+srv://ospera_user:YOUR_SECURE_PASSWORD@cluster0.mongodb.net/ospera_db?retryWrites=true&w=majority
     JWT_SECRET=change_this_to_something_super_secret_in_production
     PORT=5000
     NODE_ENV=development
     ```

9. **Test Connection**
   ```bash
   npm run dev
   ```
   You should see: `✅ MongoDB Connected: cluster0.mongodb.net`

---

## 🔑 JWT SECRET GENERATION

Generate a secure JWT secret:

### Using Node.js:
```bash
node -e "console.log(require('crypto').randomBytes(32).toString('hex'))"
```

### Copy the output and add to .env:
```env
JWT_SECRET=your_long_random_string_here
```

---

## 📱 CONNECTING FROM FLUTTER

Your Flutter frontend needs to point to backend:

In `frontend/lib/constants.dart`:
```dart
const String baseUrl = "http://localhost:5000";
```

This is already configured! ✅

---

## 🌐 CORS ORIGINS

The backend accepts requests from:
- `http://localhost:5555` - Flutter Web default
- `http://localhost:5000` - Backend itself
- `http://127.0.0.1:5555`
- `http://localhost:3000`

Add more in `backend/server.js` if needed:
```javascript
app.use(cors({
  origin: [
    'http://localhost:5555',
    'http://localhost:3000',
    'http://your-domain.com', // Add production domain here
  ],
  ...
}));
```

---

## 🚀 DEPLOYMENT ENVIRONMENTS

### Development (.env)
```env
NODE_ENV=development
PORT=5000
MONGO_URI=mongodb+srv://ospera_user:password@cluster0.mongodb.net/ospera_db
JWT_SECRET=dev_secret_key_change_in_production
```

### Production (.env.production)
```env
NODE_ENV=production
PORT=443
MONGO_URI=mongodb+srv://prod_user:secure_password@cluster0.mongodb.net/ospera_production
JWT_SECRET=very_long_secure_random_string_minimum_32_chars
```

Use production .env:
```bash
NODE_ENV=production npm start
```

---

## 🔒 SECURITY CHECKLIST

- [ ] MongoDB user created with strong password
- [ ] IP whitelisting enabled (not 0.0.0.0/0 in production)
- [ ] JWT_SECRET is long and random
- [ ] CORS only allows trusted origins
- [ ] Environment variables not in git (.gitignore)
- [ ] Sensitive data not logged
- [ ] HTTPS enabled in production
- [ ] Database backups enabled
- [ ] Regular security updates

---

## 📝 COMMON ENV CONFIGURATIONS

### Local Development (Windows)
```env
NODE_ENV=development
PORT=5000
MONGO_URI=mongodb+srv://ospera_user:password@cluster0.mongodb.net/ospera_db?retryWrites=true&w=majority
JWT_SECRET=dev_key_12345
```

### Local Development (Mac/Linux)
```env
NODE_ENV=development
PORT=5000
MONGO_URI=mongodb+srv://ospera_user:password@cluster0.mongodb.net/ospera_db?retryWrites=true&w=majority
JWT_SECRET=dev_key_12345
```

### Docker/Container
```env
NODE_ENV=production
PORT=8080
MONGO_URI=mongodb+srv://ospera_user:${MONGO_PASSWORD}@cluster0.mongodb.net/ospera_db
JWT_SECRET=${JWT_SECRET}
```

### AWS/Heroku
```env
NODE_ENV=production
PORT=${PORT}
MONGO_URI=${DATABASE_URL}
JWT_SECRET=${JWT_SECRET}
```

---

## 🧪 TESTING ENVIRONMENT

Create `.env.test`:
```env
NODE_ENV=test
PORT=5001
MONGO_URI=mongodb://localhost:27017/ospera_test
JWT_SECRET=test_secret_key
```

Run tests:
```bash
NODE_ENV=test npm test
```

---

## 🐛 DEBUGGING

### Enable detailed logging:
```env
DEBUG=ospera:*
VERBOSE=true
```

### View MongoDB queries:
```env
MONGO_DEBUG=true
```

### Add to server.js:
```javascript
if (process.env.DEBUG) {
  mongoose.set('debug', true);
}
```

---

## 🔄 ENVIRONMENT VARIABLES IN CODE

Access in code:
```javascript
// In server.js or any route
const mongoUri = process.env.MONGO_URI;
const jwtSecret = process.env.JWT_SECRET;
const port = process.env.PORT || 5000;
const nodeEnv = process.env.NODE_ENV || 'development';

console.log(`Running in ${nodeEnv} mode on port ${port}`);
```

---

## 📋 ENV VARIABLES REFERENCE

| Variable | Purpose | Example |
|----------|---------|---------|
| NODE_ENV | Environment | development, production, test |
| PORT | Server port | 5000, 8080 |
| MONGO_URI | MongoDB connection | mongodb+srv://... |
| JWT_SECRET | JWT signing key | random_string_32+ chars |

---

## ✅ VERIFICATION

Test your .env setup:
```bash
# Start server
npm run dev

# Should see:
# ✅ MongoDB Connected: cluster0.mongodb.net
# 🚀 OSPERA Backend Server Running

# Test health endpoint
curl http://localhost:5000/api/health

# Should return:
# {"status":"OK","message":"Server is running"}
```

---

**Your backend is now configured and ready! 🎉**
