# 📋 OSPERA Messaging System - Comprehensive Test Checklist

## Pre-Flight Checks

### Backend
- [ ] Backend running on port 5000
  - Command: `npm start` from backend folder
  - Verify: "🚀 OSPERA Backend Server Running" message
  
- [ ] MongoDB connection active
  - Check: Cloud.mongodb.com shows connection
  - Verify: No connection errors in backend console
  
- [ ] Environment variables set
  - [ ] MONGODB_URI configured
  - [ ] JWT_SECRET configured
  - [ ] PORT=5000

- [ ] API health check works
  - URL: `http://localhost:5000/api/health`
  - Expected: `{"status":"OK","message":"Server is running"}`

### Frontend
- [ ] Flutter installed
  - Command: `flutter --version`
  - Expected: v3.x or higher
  
- [ ] Dependencies installed
  - Command: `flutter pub get` from frontend folder
  - Verify: No resolution conflicts
  
- [ ] Chrome/Windows available for testing
  - [ ] Chrome: `flutter run -d chrome`
  - [ ] Windows: `flutter run -d windows`

## Feature Testing Matrix

### 1. Authentication & Login
**Precondition**: Backend and Frontend both running

#### Test 1.1: Admin Login
- [ ] Navigate to login screen
- [ ] Enter admin email and password
- [ ] Click login
- **Expected**: Redirected to AdminWelcomeScreen
- [ ] Verify: Message icon visible in AppBar with mail icon
- [ ] Verify: Unread count badge initially shows 0 or empty

#### Test 1.2: Supplier Login
- [ ] Navigate to login screen
- [ ] Enter supplier email and password
- [ ] Click login
- **Expected**: Redirected to SupplierDashboard
- [ ] Verify: Message icon (mail) visible in AppBar
- [ ] Verify: Chat icon still visible
- [ ] Verify: Logout button visible

#### Test 1.3: Consumer Login
- [ ] Navigate to login screen
- [ ] Enter consumer email and password
- [ ] Click login
- **Expected**: Redirected to ConsumerDashboard
- [ ] Verify: Message icon visible in AppBar
- [ ] Verify: Consumer info card displays

#### Test 1.4: Investor Login
- [ ] Navigate to login screen
- [ ] Enter investor email and password
- [ ] Click login
- **Expected**: Redirected to InvestorDashboard
- [ ] Verify: Message icon visible in AppBar
- [ ] Verify: Investment opportunities section shows

### 2. Message Composition (Stakeholder)
**Precondition**: Logged in as Supplier/Consumer/Investor

#### Test 2.1: Open Message Compose Screen
- [ ] Click message icon (mail) in AppBar
- **Expected**: SendMessageToAdminScreen opens
- [ ] Verify: Subject field visible (optional label)
- [ ] Verify: Message field visible (required label)
- [ ] Verify: "Send" button visible

#### Test 2.2: Send Message with Subject
- [ ] Enter "Test Subject - Supplier Message" in Subject
- [ ] Enter "This is a test message from supplier" in Message
- [ ] Click "Send"
- **Expected**: Toast shows "Message sent successfully"
- [ ] Verify: Screen pops back to dashboard
- [ ] No errors in console

#### Test 2.3: Send Message without Subject
- [ ] Leave Subject empty
- [ ] Enter "Message without subject" in Message
- [ ] Click "Send"
- **Expected**: Toast shows "Message sent successfully"
- [ ] Verify: Backend uses default subject

#### Test 2.4: Try Send with Empty Message
- [ ] Leave Message field empty
- [ ] Enter "Only Subject" in Subject
- [ ] Click "Send"
- **Expected**: Should show validation error or not send
- [ ] Verify: Error message displayed

#### Test 2.5: Multiple Messages from Different Users
- [ ] Logout from Supplier
- [ ] Login as Consumer
- [ ] Send message: "Test message from consumer"
- [ ] Logout and Login as Investor
- [ ] Send message: "Test message from investor"
- [ ] Verify: 3 different messages in system

### 3. Admin Inbox & Badge Notification
**Precondition**: Logged in as Admin, 3+ messages in database

#### Test 3.1: Badge Display on Welcome Screen
- [ ] Admin logs in
- [ ] Check AppBar for message icon
- [ ] **Expected**: Unread count badge shows (e.g., "3")
- [ ] Badge color: Red background with white text
- [ ] Badge size: Small circle in top-right of icon

#### Test 3.2: Badge Auto-Refresh
- [ ] Open admin portal in window 1
- [ ] Note unread count (e.g., "3")
- [ ] Open new tab, login as Supplier
- [ ] Send new message: "New message from supplier"
- [ ] Return to admin window 1
- [ ] Wait 10 seconds
- [ ] **Expected**: Badge updates to "4" (or shows current unread count)
- [ ] No manual refresh needed

#### Test 3.3: Click Badge to Open Message Center
- [ ] Click message icon (not badge, the icon itself)
- **Expected**: AdminMessageCenterScreen opens
- [ ] Verify: Loading completes
- [ ] Verify: Message list displays

#### Test 3.4: Badge Disappears When Zero
- [ ] Open admin and check badge
- [ ] Mark all messages as read (if feature available)
- [ ] Wait 10 seconds
- [ ] **Expected**: Badge disappears or shows "0"
- [ ] Icon remains, badge hidden

### 4. Admin Message Center
**Precondition**: Logged in as Admin, 3+ messages in inbox

#### Test 4.1: Message List Display
- [ ] Open AdminMessageCenterScreen
- [ ] **Expected**: 
  - [ ] All messages listed (newest first)
  - [ ] Each message shows: sender name, role badge, email, preview
  - [ ] Status badge: OPEN (blue), REPLIED (green), or CLOSED
  - [ ] Unread messages highlighted in accent color
  
#### Test 4.2: Message Information Display
- [ ] Look at first message in list
- [ ] **Verify**:
  - [ ] Sender name appears (e.g., "John's Supplies Co")
  - [ ] Role badge shows: [SUPPLIER], [CONSUMER], or [INVESTOR]
  - [ ] Email visible: john@supplies.com
  - [ ] Message preview (2 lines): "Message text... (truncated)"
  - [ ] Subject visible above preview
  - [ ] Status badge: OPEN/REPLIED/CLOSED

#### Test 4.3: Filter by Status
- [ ] Note messages with OPEN status (blue)
- [ ] Note messages with REPLIED status (green)
- [ ] Note messages with CLOSED status (gray)
- [ ] Can see all status types in list
- [ ] **Expected**: Different colors for each status

#### Test 4.4: Manual Refresh
- [ ] Look at current message count
- [ ] Click refresh button (spinner icon)
- [ ] **Expected**: 
  - [ ] Spinner appears during refresh
  - [ ] List updates (if new messages added)
  - [ ] Spinner disappears

#### Test 4.5: Auto-Refresh
- [ ] Sit on AdminMessageCenterScreen for 5+ seconds
- [ ] Open new tab, login as different stakeholder
- [ ] Send new message
- [ ] Return to admin tab
- [ ] Wait for 5 seconds
- [ ] **Expected**: New message appears in list without manual refresh

#### Test 4.6: Tap Message to Open Thread
- [ ] Click on any message in list
- **Expected**: AdminMessageThreadScreen opens
- [ ] Original message displays at top
- [ ] Replies display below
- [ ] Reply input field visible at bottom

### 5. Admin Message Thread & Replies
**Precondition**: Admin viewing message thread

#### Test 5.1: Original Message Display
- [ ] Open a message thread
- [ ] **Verify** original message shows:
  - [ ] Sender avatar (initials or icon)
  - [ ] Sender name: "John's Supplies Co"
  - [ ] Sender role: "SUPPLIER"
  - [ ] Sender email: john@supplies.com
  - [ ] Subject: "[Displayed at top]"
  - [ ] Message body: Full message text
  - [ ] Timestamp: Date and time sent

#### Test 5.2: Existing Replies Display
- [ ] Scroll down in thread (if any replies exist)
- [ ] **Verify** each reply shows:
  - [ ] Admin avatar
  - [ ] Admin name: "OSPERA Admin"
  - [ ] Admin email
  - [ ] Reply text
  - [ ] Timestamp of reply
  - [ ] Proper indentation/styling

#### Test 5.3: Reply Input Field
- [ ] Verify reply input area at bottom of thread
- [ ] **Verify**:
  - [ ] Text field accepts multi-line input
  - [ ] "Send Reply" button visible
  - [ ] Field has placeholder text

#### Test 5.4: Send Reply
- [ ] Type reply: "Thank you for your inquiry. We will process this request."
- [ ] Click "Send Reply"
- **Expected**: 
  - [ ] Toast shows "Reply sent successfully"
  - [ ] Reply appears in thread immediately
  - [ ] Admin name, email, timestamp shown
  - [ ] Input field clears
  - [ ] Message status changes to "REPLIED"

#### Test 5.5: Multiple Replies
- [ ] Send first reply: "First response"
- [ ] Verify reply appears
- [ ] Send second reply: "Additional information"
- [ ] Verify both replies visible in order
- [ ] Both have timestamps
- [ ] Conversation flows logically

#### Test 5.6: Status Update to Replied
- [ ] Go back to message list (via back button or navigation)
- [ ] Find the message you just replied to
- [ ] **Expected**: Status badge changed from "OPEN" to "REPLIED"
- [ ] Color changed to green

### 6. Stakeholder View My Messages
**Precondition**: Logged in as Stakeholder who sent messages

#### Test 6.1: Send Message and Store
- [ ] Login as Supplier
- [ ] Send 2 messages to admin
- [ ] Verify both show "sent successfully"
- [ ] **Expected**: Messages stored in database

#### Test 6.2: View Sent Messages (if endpoint available)
- [ ] Navigate to check sent messages (if UI available)
- [ ] **Verify**: 
  - [ ] Own sent messages appear
  - [ ] Admin replies visible below sent messages
  - [ ] Timestamps preserved
  - [ ] Can see conversation history

#### Test 6.3: Multiple Stakeholders Same Thread
- [ ] Login as Supplier
- [ ] View sent messages with replies from admin
- [ ] Logout
- [ ] Login as different stakeholder
- [ ] Send different message to admin
- [ ] Verify: Own sent message appears
- [ ] Other stakeholder's message NOT visible

### 7. Database Integrity & Backend
**Precondition**: Messages sent and received

#### Test 7.1: Check Database Documents
- [ ] Login to MongoDB Atlas
- [ ] Navigate to: ospera → messages collection
- [ ] **Verify** documents contain:
  - [ ] senderId, senderRole, senderName, senderEmail
  - [ ] subject, message, status
  - [ ] replies array with admin responses
  - [ ] createdAt, updatedAt, readAt timestamps

#### Test 7.2: Message Status Values
- [ ] Check different message documents
- [ ] **Verify** status is one of: "open", "replied", "closed"
- [ ] Messages without replies: "open"
- [ ] Messages with admin replies: "replied"
- [ ] Closed messages: "closed"

#### Test 7.3: TTL Index Verification
- [ ] Check MongoDB indexes on messages collection
- [ ] **Verify**: TTL index exists (expireAfterSeconds: 7776000 = 90 days)
- [ ] Messages should auto-delete after 90 days

#### Test 7.4: API Endpoint Testing (using Postman or curl)

**Test: POST /api/messages/send-to-admin**
```
POST http://localhost:5000/api/messages/send-to-admin
Header: x-auth-token: [valid-token]
Body: {
  "subject": "Test from API",
  "message": "Testing via API"
}
Expected: 201 Created with message object
```

**Test: GET /api/messages/admin/inbox**
```
GET http://localhost:5000/api/messages/admin/inbox
Header: x-auth-token: [admin-token]
Expected: 200 with message array, unreadCount field
```

**Test: GET /api/messages/admin/unread-count**
```
GET http://localhost:5000/api/messages/admin/unread-count
Header: x-auth-token: [admin-token]
Expected: 200 with {"unreadCount": 3}
```

**Test: POST /api/messages/admin/reply/:messageId**
```
POST http://localhost:5000/api/messages/admin/reply/[messageId]
Header: x-auth-token: [admin-token]
Body: {"replyMessage": "Admin response"}
Expected: 200 with updated message object
```

### 8. Cross-Browser & Responsiveness
**Precondition**: Frontend running

#### Test 8.1: Chrome Web
- [ ] Run `flutter run -d chrome`
- [ ] Test all features on Chrome
- [ ] **Verify**: 
  - [ ] Responsive on desktop
  - [ ] Buttons clickable
  - [ ] No layout issues
  - [ ] Responsive text sizing

#### Test 8.2: Firefox (optional)
- [ ] Run `flutter run -d firefox` (if supported)
- [ ] Test basic functionality
- [ ] **Verify**: Same behavior as Chrome

#### Test 8.3: Mobile Responsiveness
- [ ] Run on Android emulator or iOS simulator
- [ ] **Verify**: 
  - [ ] AppBar buttons properly spaced
  - [ ] Message lists scrollable
  - [ ] Forms responsive
  - [ ] No horizontal scroll needed

### 9. Error Handling & Edge Cases
**Precondition**: System ready for testing

#### Test 9.1: Invalid Token
- [ ] Manually clear localStorage/cookies
- [ ] Try accessing message center directly
- **Expected**: Should redirect to login or show error

#### Test 9.2: Empty Message
- [ ] Try sending empty message
- **Expected**: Validation error or toast message

#### Test 9.3: Network Failure Simulation
- [ ] Turn off backend server
- [ ] Try to send message from stakeholder
- **Expected**: Error toast message
- [ ] No crash or freeze
- [ ] App recovers when backend returns

#### Test 9.4: Session Timeout
- [ ] Login as admin
- [ ] Wait for token to expire (if applicable)
- [ ] Try to fetch messages
- **Expected**: Should prompt re-login or show error

#### Test 9.5: Concurrent Edits
- [ ] Open message in two browser tabs
- [ ] Admin replies in tab 1
- [ ] Check tab 2
- **Expected**: Tab 2 reflects updated message (on refresh)

### 10. Performance & Load Testing
**Precondition**: System ready with test data

#### Test 10.1: Large Message List
- [ ] Create 50+ messages in database
- [ ] Load admin message center
- **Expected**: 
  - [ ] Loads within 2 seconds
  - [ ] List scrolls smoothly
  - [ ] No UI freeze

#### Test 10.2: Large Message Thread
- [ ] Create message with 20+ replies
- [ ] Open thread
- **Expected**:
  - [ ] Loads within 1 second
  - [ ] Scrolling smooth
  - [ ] All replies visible

#### Test 10.3: Rapid Messages
- [ ] Send 5 messages quickly
- [ ] Check admin badge updates
- **Expected**: Badge count increases correctly
- [ ] All messages appear in inbox

#### Test 10.4: Badge Auto-Refresh Under Load
- [ ] Admin portal open
- [ ] Multiple stakeholders sending messages rapidly
- [ ] Badge updates every 10 seconds
- **Expected**: Badge reflects current count

## Regression Testing

### Previously Implemented Features (Should Still Work)
- [ ] 2FA setup and verification
- [ ] Admin freeze/unfreeze supplier
- [ ] Supplier see freeze notification
- [ ] Color scheme (Cyan/Green/Dark Blue) throughout app
- [ ] Supplier-admin chat functionality
- [ ] Admin pending requests
- [ ] User registration
- [ ] JWT authentication
- [ ] Role-based access control

## Sign-Off Checklist

### Frontend Tests
- [ ] Message button appears on all stakeholder dashboards
- [ ] Message button functionality works (opens compose screen)
- [ ] Admin badge shows correct unread count
- [ ] Message center displays all messages with formatting
- [ ] Message thread shows original + replies
- [ ] Reply functionality updates status
- [ ] Auto-refresh works (10s for badge, 5s for center)
- [ ] All navigation works properly
- [ ] No console errors during testing
- [ ] Responsive on desktop and mobile

### Backend Tests
- [ ] All message endpoints return correct responses
- [ ] Authentication required for all protected routes
- [ ] Database stores messages correctly
- [ ] TTL index will auto-delete after 90 days
- [ ] Status updates correctly (open → replied)
- [ ] Unread count calculation accurate
- [ ] No unhandled errors in console
- [ ] CORS headers correct for web requests

### Integration Tests
- [ ] Stakeholder → Admin message flow complete
- [ ] Multiple stakeholders can message
- [ ] Admin replies update correctly
- [ ] Real-time updates work (auto-refresh)
- [ ] Session persists across page refresh
- [ ] Logout clears token and redirects
- [ ] Login routes to correct dashboard by role

### Documentation
- [ ] MESSAGING_SYSTEM_COMPLETE.md is accurate
- [ ] COMPLETE_RUN_GUIDE.md works as described
- [ ] This checklist covers all features
- [ ] API endpoints documented
- [ ] Database schema documented
- [ ] Known issues documented (if any)

## Final Validation

- [ ] All tests PASSED
- [ ] No critical bugs found
- [ ] System ready for production
- [ ] Documentation complete
- [ ] Code properly formatted
- [ ] No console warnings/errors
- [ ] Performance acceptable
- [ ] Security measures in place

## Known Issues (if any)

1. [List any known issues here]
2. [Issue title] - [Description] - [Workaround if available]

## Next Testing Phase

- [ ] User acceptance testing (UAT) with stakeholders
- [ ] Performance load testing with 1000+ messages
- [ ] Security penetration testing
- [ ] Mobile app optimization testing
- [ ] Email notification testing (when implemented)

---

**Test Conducted By**: ________________
**Date**: ________________
**Test Environment**: [Web/Mobile/Desktop]
**Browser/Platform**: ________________
**Result**: PASSED / FAILED / PARTIAL

**Notes**:
________________________________________________________________________________
________________________________________________________________________________

