# Credit Tier System Documentation

## Overview
The OSPERA Credit Tier System provides a comprehensive credit management solution with tier-based limits and transaction tracking.

## Credit Tiers

| Tier | Credit Limit | Description |
|------|-------------|-------------|
| Bronze | ₨50,000 | Basic tier for new users |
| Silver | ₨100,000 | Standard tier for established users |
| Gold | ₨250,000 | Premium tier for trusted partners |
| Platinum | ₨500,000 | Elite tier for high-volume clients |

## Database Schema

### User Model Extensions
```javascript
{
  // ... existing fields ...
  tier: {
    type: String,
    enum: ['Bronze', 'Silver', 'Gold', 'Platinum'],
    default: 'Bronze'
  },
  creditLimit: {
    type: Number,
    default: function() {
      // Returns limit based on tier
      const limits = {
        'Bronze': 50000,
        'Silver': 100000,
        'Gold': 250000,
        'Platinum': 500000
      };
      return limits[this.tier] || 50000;
    }
  },
  usedCredit: {
    type: Number,
    default: 0,
    min: 0
  }
}
```

### CreditTransaction Model
```javascript
{
  userId: ObjectId (ref: User),
  amount: Number (min: 0),
  status: String (enum: ['pending', 'approved', 'rejected', 'paid']),
  dueDate: Date (required for approved transactions),
  description: String,
  approvedBy: ObjectId (ref: User),
  approvedAt: Date,
  paidAt: Date,
  createdAt: Date,
  updatedAt: Date
}
```

## API Endpoints

### User Endpoints (`/api/credit`)

| Method | Endpoint | Description | Auth |
|--------|----------|-------------|------|
| POST | `/request` | Request credit | User |
| GET | `/my-transactions` | Get user's transactions | User |
| GET | `/status` | Get credit status | User |
| POST | `/pay/:id` | Make payment | User |

### Admin Endpoints (`/api/credit/admin`)

| Method | Endpoint | Description | Auth |
|--------|----------|-------------|------|
| GET | `/pending` | Get pending requests | Admin |
| POST | `/approve/:id` | Approve credit request | Admin |
| POST | `/reject/:id` | Reject credit request | Admin |
| GET | `/overdue` | Get overdue payments | Admin |
| PUT | `/user/:id/tier` | Update user tier | Admin |

## Business Logic

### Credit Request Flow
1. User requests credit (up to available limit)
2. Admin reviews and approves/rejects
3. If approved, due date is set and credit is allocated
4. User makes payment when due
5. Credit is released upon payment

### Validation Rules
- Used credit cannot exceed credit limit
- Due dates must be in the future for approvals
- Payments can only be made on approved transactions
- Tier upgrades require sufficient available credit

### Available Credit Calculation
```
Available Credit = Credit Limit - Total Approved Credit Used
```

## Usage Examples

### Request Credit
```javascript
POST /api/credit/request
Headers: { "x-auth-token": "jwt-token" }
Body: {
  "amount": 25000,
  "description": "Working capital for new project"
}
```

### Approve Credit Request (Admin)
```javascript
POST /api/credit/admin/approve/{transactionId}
Headers: { "x-auth-token": "admin-jwt" }
Body: {
  "dueDate": "2026-05-15T00:00:00.000Z"
}
```

### Make Payment
```javascript
POST /api/credit/pay/{transactionId}
Headers: { "x-auth-token": "jwt-token" }
```

### Update User Tier (Admin)
```javascript
PUT /api/credit/admin/user/{userId}/tier
Headers: { "x-auth-token": "admin-jwt" }
Body: {
  "tier": "Gold"
}
```

## Response Examples

### Credit Status Response
```json
{
  "tier": "Silver",
  "creditLimit": 100000,
  "usedCredit": 25000,
  "availableCredit": 75000,
  "pendingRequests": 2,
  "pendingAmount": 15000
}
```

### Transaction Response
```json
{
  "_id": "transaction-id",
  "userId": "user-id",
  "amount": 25000,
  "status": "approved",
  "dueDate": "2026-05-15T00:00:00.000Z",
  "description": "Working capital",
  "approvedBy": "admin-id",
  "approvedAt": "2026-04-21T10:00:00.000Z",
  "createdAt": "2026-04-21T09:00:00.000Z"
}
```

## Error Handling

### Common Error Responses
- `400 Bad Request`: Invalid amount, exceeds limit, invalid dates
- `403 Forbidden`: Insufficient permissions
- `404 Not Found`: User/transaction not found
- `500 Server Error`: Database or server issues

### Validation Errors
- Credit request exceeds available limit
- Due date is in the past
- Tier downgrade would exceed new limit
- Payment on non-approved transaction

## Indexes and Performance

### Database Indexes
```javascript
// Efficient user transaction queries
CreditTransactionSchema.index({ userId: 1, createdAt: -1 });

// Overdue payment queries
CreditTransactionSchema.index({ status: 1, dueDate: 1 });

// Status-based filtering
CreditTransactionSchema.index({ userId: 1, status: 1 });
```

## Security Considerations

- All endpoints require JWT authentication
- Admin-only endpoints check user role
- Users can only access their own transactions
- Credit limits prevent over-allocation
- Transaction status prevents double-spending

## Monitoring and Maintenance

### Key Metrics to Monitor
- Total credit utilization by tier
- Overdue payment rates
- Average approval time
- Credit request volume

### Maintenance Tasks
- Review overdue payments weekly
- Audit credit limits quarterly
- Clean up old transaction records
- Monitor database performance

## Integration Points

### Existing Systems
- User authentication and authorization
- Admin panel for user management
- Notification system for approvals
- Reporting system for credit analytics

### Future Enhancements
- Automatic payment reminders
- Credit scoring system
- Interest calculation
- Multi-currency support
- Integration with payment gateways