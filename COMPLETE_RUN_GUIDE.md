# 🚀 OSPERA App - Complete Setup & Run Guide

## Quick Start (5 Minutes)

### 1. Backend Setup & Run
```bash
# Navigate to backend directory
cd backend

# Install dependencies (first time only)
npm install

# Start the server
npm start
# Expected output:
# ╔════════════════════════════════════════╗
# ║   🚀 OSPERA Backend Server Running    ║
# ║   Port: 5000                           ║
# ║   Environment: development             ║
# ╚════════════════════════════════════════╝
```

### 2. Frontend Setup & Run (in separate terminal)
```bash
# Navigate to frontend directory
cd frontend

# Get dependencies (first time only)
flutter pub get

# Run on Chrome Web
flutter run -d chrome

# Or run on Windows Desktop
flutter run -d windows

# Or run on Android (if emulator running)
flutter run
```

## System Architecture

```
┌─────────────────────────────────────┐
│    OSPERA Application (2026)        │
├─────────────────────────────────────┤
│                                     │
│  Frontend (Flutter/Dart)            │  Backend (Node.js)
│  ├─ Admin Portal                    │  ├─ Express Server (5000)
│  ├─ Supplier Dashboard              │  ├─ MongoDB Atlas
│  ├─ Consumer Dashboard              │  ├─ JWT Auth
│  └─ Investor Dashboard              │  └─ REST APIs
│                                     │
└─────────────────────────────────────┘
        ↓ HTTP/WebSocket ↓
        (CORS Enabled)
```

## Features Implemented

### Session 1 (Jan 26, 2026)
✅ **Color Scheme**
- Cyan (#00B5E2) - Primary
- Green (#00C897) - Secondary/Success
- Dark Blue (#1A2536) - Background

✅ **Supplier Freeze/Unfreeze**
- Admin can freeze/unfreeze supplier accounts
- Frozen suppliers see lock screen
- Can't access dashboard when frozen

✅ **Freeze Notifications**
- Dedicated freeze notification screen
- Shows freeze reason
- Contact admin option

✅ **Supplier-Admin Chat**
- Real-time chat between supplier and admin
- Message history
- User avatars and timestamps

### Session 2 (Jan 27, 2026)
✅ **Universal Messaging System**
- All stakeholders (Supplier, Consumer, Investor) can message admin
- Message composition with optional subject
- Admin inbox with unread count badge
- Message thread with reply system
- Auto-refresh and real-time notifications
- Message status tracking (OPEN, REPLIED, CLOSED)
- 90-day auto-delete with TTL index

## User Roles & Access

### Admin
- ✅ View all messages from all stakeholders
- ✅ Reply to messages and manage threads
- ✅ See unread count badge in AppBar
- ✅ Auto-refresh every 10 seconds
- ✅ Manage supplier freeze/unfreeze
- ✅ View supplier/investor/consumer lists

### Supplier
- ✅ Send messages to admin
- ✅ View replies from admin
- ✅ Chat with admin (1-on-1)
- ✅ View own products
- ✅ Manage RFQs and orders
- ❌ Cannot freeze other suppliers

### Consumer
- ✅ Send messages to admin
- ✅ View replies from admin
- ⏳ Consumer features coming soon

### Investor
- ✅ Send messages to admin
- ✅ View replies from admin
- ⏳ Investment features coming soon

## Testing Scenarios

### Scenario 1: Supplier Sends Message
```
1. Login as Supplier
2. Click mail icon in top-right
3. Enter message and click Send
4. Admin sees unread count badge
5. Admin clicks badge to see message
6. Admin clicks message to open thread
7. Admin adds reply and sends
8. Supplier refreshes to see reply
```

### Scenario 2: Multiple Stakeholders
```
1. Login as Supplier → Send message
2. Logout → Login as Consumer
3. Send different message
4. Logout → Login as Investor
5. Send another message
6. Logout → Login as Admin
7. See all 3 messages in inbox
8. Can filter or reply to each
```

### Scenario 3: Reply Thread
```
1. Admin opens message thread
2. Sees original message from stakeholder
3. Sees any previous replies
4. Adds new reply with timestamp
5. Status updates to REPLIED
6. Stakeholder refreshes to see reply
```

## Important Files & Their Purposes

### Backend
```
backend/
├── server.js                 → Main Express app
├── config/db.js              → MongoDB connection
├── middleware/auth.js        → JWT authentication
├── models/
│   ├── User.js               → User schema
│   ├── Message.js            → Message schema (NEW)
│   └── Chat.js               → Chat schema
├── routes/
│   ├── auth.js               → Authentication endpoints
│   ├── admin.js              → Admin endpoints
│   ├── supplier.js           → Supplier endpoints
│   ├── messages.js           → Messaging endpoints (NEW)
│   └── chat.js               → Chat endpoints
├── package.json              → Dependencies
└── .env                       → Environment variables
```

### Frontend
```
frontend/
├── lib/
│   ├── main.dart             → App entry point
│   ├── routes.dart           → Route definitions
│   ├── constants.dart        → Colors and constants
│   ├── screens/
│   │   ├── login_screen.dart
│   │   ├── admin_welcome_screen.dart
│   │   ├── supplier_dashboard.dart
│   │   ├── consumer_dashboard.dart    (NEW)
│   │   ├── investor_dashboard.dart    (NEW)
│   │   ├── send_message_to_admin_screen.dart (NEW)
│   │   ├── admin_message_center_screen.dart (NEW)
│   │   ├── admin_message_thread_screen.dart (NEW)
│   │   └── [other screens]
│   └── services/
│       ├── auth_service.dart
│       └── [other services]
├── pubspec.yaml              → Flutter dependencies
└── .env                       → API configuration
```

## API Endpoints Summary

### Message Endpoints
```
POST   /api/messages/send-to-admin          → Send message to admin
GET    /api/messages/admin/inbox            → Get all admin messages
GET    /api/messages/admin/message/:id      → Get message thread
POST   /api/messages/admin/reply/:id        → Reply to message
GET    /api/messages/admin/unread-count     → Get unread badge count
GET    /api/messages/my-messages            → Get stakeholder's sent messages
PUT    /api/messages/mark-read/:id          → Mark message as read
```

### Other Endpoints
```
POST   /api/auth/register                   → Register new user
POST   /api/auth/login                      → User login
GET    /api/admin/suppliers                 → List all suppliers
POST   /api/supplier/freeze/:id             → Freeze supplier
POST   /api/supplier/unfreeze/:id           → Unfreeze supplier
GET    /api/chat/messages/:supplierId       → Get chat history
POST   /api/chat/send                       → Send chat message
```

## Environment Variables

### Backend (.env)
```
PORT=5000
MONGODB_URI=mongodb+srv://user:pass@cluster.mongodb.net/ospera
NODE_ENV=development
JWT_SECRET=your_jwt_secret_key
```

### Frontend (.env)
```
API_BASE_URL=http://localhost:5000
```

## Troubleshooting

### Issue: Backend won't connect to MongoDB
**Solution**:
- Check MongoDB Atlas connection string in .env
- Ensure IP whitelist includes your IP
- Test connection: `mongodb+srv://...` in MongoDB Compass

### Issue: Frontend can't reach backend
**Solution**:
- Verify backend is running on port 5000
- Check CORS is enabled in server.js
- For web: use `localhost:5000`
- For mobile: use emulator IP `10.0.2.2:5000`

### Issue: Message button not appearing
**Solution**:
- Ensure you're using the latest dashboard screen
- Check imports include SendMessageToAdminScreen
- Rebuild the app: `flutter clean && flutter pub get`

### Issue: Admin doesn't see unread badge
**Solution**:
- Check browser console for errors
- Verify token is valid and not expired
- Try refreshing the page
- Check MongoDB connection

### Issue: Message send fails
**Solution**:
- Verify you're authenticated (logged in)
- Check x-auth-token header in requests
- Ensure message field is not empty
- Check backend logs for errors

## Performance Monitoring

### Real-time Updates
- Admin badge checks: Every 10 seconds
- Message center auto-refresh: Every 5 seconds
- Stakeholder checks for replies: On demand

### Database
- TTL index auto-deletes messages: After 90 days
- Indexes on senderId and senderRole for fast queries

## Security Features

✅ **JWT Authentication**
- Token-based auth with x-auth-token header
- Token expires after login session

✅ **Role-based Access Control**
- Only authenticated users can send messages
- Only admin can view all messages
- Stakeholders only see own messages

✅ **Input Validation**
- Message field required
- Subject optional
- Email validation
- Role validation

✅ **CORS Protection**
- Whitelist origins in production
- Currently allowing all for development

## Version History

**v1.0 (2026-01-27)**
- Initial release with color scheme, freeze feature, chat, and messaging

**Previous**
- 2FA setup and verification screens
- Admin panel with supplier/investor/consumer management
- KYC verification system

## Support & Documentation

- **Full Documentation**: See MESSAGING_SYSTEM_COMPLETE.md
- **Admin Panel Guide**: See ADMIN_PANEL_QUICK_REFERENCE.md
- **2FA Setup**: See 2FA_COMPLETE_GUIDE.md
- **Architecture**: See ARCHITECTURE.md

## Next Steps

1. ✅ Complete messaging system
2. ⏳ Consumer features
3. ⏳ Investor features
4. ⏳ Payment integration
5. ⏳ Notification emails
6. ⏳ Mobile app optimization

---

**Ready to run?** Start with the Quick Start section above! 🎯
