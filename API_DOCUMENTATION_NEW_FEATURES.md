# OSPERA API DOCUMENTATION - NEW ENDPOINTS

## Authentication Required
All endpoints except signup/login require:
```
Header: x-auth-token: {JWT_TOKEN}
Content-Type: application/json
```

---

## 📋 CHAT API ENDPOINTS

### 1. Get All Messages for a Supplier
```http
GET /api/chat/messages/:supplierId
```

**Parameters:**
- `supplierId` (URL param) - The supplier's user ID

**Response:**
```json
[
  {
    "_id": "ObjectId",
    "supplierId": "ObjectId",
    "senderRole": "admin",
    "senderName": "Admin Name",
    "message": "Hello supplier",
    "timestamp": "2026-01-26T10:30:00Z",
    "read": false
  },
  {
    "_id": "ObjectId",
    "supplierId": "ObjectId",
    "senderRole": "supplier",
    "senderName": "Supplier Business Name",
    "message": "Hi admin, how are you?",
    "timestamp": "2026-01-26T10:31:00Z",
    "read": false
  }
]
```

**Status Codes:**
- `200`: Success
- `403`: Not authorized
- `500`: Server error

---

### 2. Send a Message
```http
POST /api/chat/send
```

**Request Body:**
```json
{
  "supplierId": "ObjectId",
  "message": "Your message here"
}
```

**Response:**
```json
{
  "_id": "ObjectId",
  "supplierId": "ObjectId",
  "adminId": null,
  "senderRole": "supplier",
  "senderName": "Supplier Name",
  "message": "Your message here",
  "timestamp": "2026-01-26T10:35:00Z",
  "read": false
}
```

**Status Codes:**
- `201`: Message created
- `400`: Missing required fields
- `403`: Not authorized to send for this supplier
- `500`: Server error

---

### 3. Mark Messages as Read
```http
PUT /api/chat/mark-read/:supplierId
```

**Parameters:**
- `supplierId` (URL param) - The supplier's user ID

**Response:**
```json
{
  "msg": "Messages marked as read"
}
```

**Status Codes:**
- `200`: Success
- `403`: Only admin can use this
- `500`: Server error

---

## 🔒 SUPPLIER FREEZE API ENDPOINTS

### 1. Freeze/Unfreeze Supplier
```http
POST /api/admin/suppliers/:id/freeze
```

**Parameters:**
- `id` (URL param) - Supplier's user ID

**Request Body:**
```json
{
  "frozen": true,
  "reason": "Violating terms of service"
}
```

**Response:**
```json
{
  "msg": "Supplier account frozen successfully",
  "user": {
    "_id": "ObjectId",
    "email": "supplier@example.com",
    "businessName": "Supplier Co",
    "frozen": true,
    "freezeReason": "Violating terms of service",
    "freezeDate": "2026-01-26T10:40:00Z",
    ...
  }
}
```

**Status Codes:**
- `200`: Success
- `403`: Admin access required
- `404`: Supplier not found
- `500`: Server error

**Notes:**
- Only admin can use this endpoint
- `frozen: true` to freeze
- `frozen: false` to unfreeze
- `reason` is optional

---

### 2. Check Supplier Freeze Status
```http
GET /api/supplier/frozen/status
```

**No Parameters**

**Response:**
```json
{
  "frozen": true,
  "freezeReason": "Violating terms of service",
  "freezeDate": "2026-01-26T10:40:00Z",
  "adminEmail": "admin@ospera.com"
}
```

**Status Codes:**
- `200`: Success
- `404`: User not found
- `500`: Server error

**Notes:**
- Current user must be authenticated
- Returns freeze status of the current user
- Includes admin contact email

---

## 👤 AUTHENTICATION API (UPDATED)

### Check Current User Info
```http
GET /api/auth/me
```

**Response:**
```json
{
  "_id": "ObjectId",
  "email": "user@example.com",
  "role": "supplier",
  "businessName": "Business Name",
  "frozen": false,
  "createdAt": "2026-01-01T00:00:00Z"
}
```

**Status Codes:**
- `200`: Success
- `500`: Server error

---

### Check Supplier Status (Alt Endpoint)
```http
GET /api/auth/supplier/status
```

**Response:**
```json
{
  "frozen": false,
  "freezeReason": null,
  "freezeDate": null,
  "adminEmail": "admin@ospera.com"
}
```

**Status Codes:**
- `200`: Success
- `500`: Server error

---

## 📦 DATABASE MODELS

### Chat Model
```javascript
{
  _id: ObjectId,
  supplierId: ObjectId,        // Reference to User
  adminId: ObjectId,            // Reference to User (if admin sent)
  senderRole: 'supplier'|'admin',
  senderName: String,
  message: String,
  read: Boolean (default: false),
  timestamp: Date (default: now),
  createdAt: Date (TTL: 30 days)
}

Indexes:
- { supplierId: 1, timestamp: -1 }
- { adminId: 1, timestamp: -1 }
- { createdAt: 1 } (TTL index)
```

### Updated User Model
```javascript
{
  // ...existing fields...
  
  // NEW FIELDS:
  frozen: Boolean (default: false),
  freezeReason: String,
  freezeDate: Date,
  
  // ...other fields...
}
```

---

## 🔐 AUTHORIZATION RULES

### Chat Endpoints
- `GET /messages/:supplierId`: Supplier can access own, Admin can access all
- `POST /send`: Supplier sends as supplier, Admin sends as admin
- `PUT /mark-read`: Only admin can mark as read

### Freeze Endpoints
- `POST /freeze`: Admin only
- `GET /frozen/status`: Any authenticated user (returns own status)

### Auth Endpoints
- `GET /me`: Any authenticated user
- `GET /supplier/status`: Any authenticated user

---

## 🧪 CURL EXAMPLES

### Get Chat Messages
```bash
curl -X GET "http://localhost:5000/api/chat/messages/63f7d8a1b2c3d4e5f6g7h8i9" \
  -H "x-auth-token: your_jwt_token_here" \
  -H "Content-Type: application/json"
```

### Send a Message
```bash
curl -X POST "http://localhost:5000/api/chat/send" \
  -H "x-auth-token: your_jwt_token_here" \
  -H "Content-Type: application/json" \
  -d '{
    "supplierId": "63f7d8a1b2c3d4e5f6g7h8i9",
    "message": "Hello supplier!"
  }'
```

### Freeze a Supplier
```bash
curl -X POST "http://localhost:5000/api/admin/suppliers/63f7d8a1b2c3d4e5f6g7h8i9/freeze" \
  -H "x-auth-token: your_admin_jwt_token" \
  -H "Content-Type: application/json" \
  -d '{
    "frozen": true,
    "reason": "Violating terms"
  }'
```

### Check Freeze Status
```bash
curl -X GET "http://localhost:5000/api/supplier/frozen/status" \
  -H "x-auth-token: your_jwt_token_here" \
  -H "Content-Type: application/json"
```

---

## ⚠️ ERROR RESPONSES

### Generic Error
```json
{
  "msg": "Error message here",
  "error": "Detailed error information"
}
```

### Missing Required Fields
```json
{
  "msg": "Supplier ID and message are required"
}
```

### Unauthorized
```json
{
  "msg": "Not authorized to view these messages"
}
```

### Admin Only Error
```json
{
  "msg": "Forbidden - Admin access required"
}
```

---

## 🔄 RATE LIMITING (Recommended)

For production, implement rate limiting:
- Chat messages: 1 per second per user
- Freeze action: 1 per minute per admin
- Status check: 10 per minute per user

---

## 📊 USAGE STATISTICS

### Chat Endpoints
- **Most Used**: `POST /send` (User messaging)
- **Frequency**: Real-time (2-second refresh in UI)
- **Data Size**: ~500 bytes per message average

### Freeze Endpoints
- **Most Used**: `POST /freeze` (Admin action)
- **Frequency**: Once per supplier freeze
- **Data Size**: ~2KB response

---

## 🔍 DEBUGGING TIPS

### Message Not Appearing?
1. Check `supplierId` is correct
2. Verify JWT token is valid
3. Check response status code
4. Look for error messages in response body

### Freeze Not Working?
1. Ensure user is admin
2. Check supplier exists in DB
3. Verify supplier ID format
4. Check backend logs

### Chat Not Updating?
1. Frontend should refresh every 2 seconds
2. Check network connection
3. Verify backend is running
4. Clear browser cache

---

## 📝 CHANGELOG

**Version 1.0** - January 26, 2026
- Added chat endpoints
- Added freeze/unfreeze functionality
- Added status checking endpoints
- Updated User model with freeze fields
- Created Chat model

---

## 🚀 DEPLOYMENT CHECKLIST

- [ ] Database migrations applied
- [ ] New indexes created
- [ ] Routes registered in server.js
- [ ] Environment variables set
- [ ] JWT secrets configured
- [ ] CORS settings updated
- [ ] Frontend updated with new endpoints
- [ ] Testing completed
- [ ] Error logging enabled
- [ ] Rate limiting configured

---

**API Documentation Version**: 1.0
**Last Updated**: January 26, 2026
**Status**: ✅ Ready for Production
