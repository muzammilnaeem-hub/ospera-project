# OSPERA Admin Panel - Visual Guide & Screen Layouts

## Admin Application Flow

```
┌─────────────────────────────────────────────────────────────┐
│                    OSPERA APPLICATION                        │
└─────────────────────────────────────────────────────────────┘
                              │
                    User Role Selection
                    ├─ Supplier
                    ├─ Consumer
                    ├─ Investor
                    └─ Admin
                              │
                    ┌─────────┴──────────┐
                    │                    │
            SUPPLIER LOGIN          ADMIN LOGIN
                    │                    │
            Pending Approval    Admin Welcome Screen
                    │         (4 Buttons)
                    │         ├─ Supplier
                    │         ├─ Investor
                    │         ├─ Consumer
                    │         └─ Pending Request
                    │
            Admin Approves → Supplier Can Login
```

---

## 📱 Screen Layouts

### **1. Admin Welcome Screen**

```
┌──────────────────────────────────────┐
│  ≡  OSPERA Admin           Logout    │
├──────────────────────────────────────┤
│                                      │
│    Welcome to OSPERA Admin           │
│                                      │
│  ┌──────────────┐  ┌──────────────┐ │
│  │   🏢         │  │   📈         │ │
│  │              │  │              │ │
│  │  Supplier    │  │  Investor    │ │
│  │              │  │              │ │
│  └──────────────┘  └──────────────┘ │
│                                      │
│  ┌──────────────┐  ┌──────────────┐ │
│  │   🛒         │  │   ⏳         │ │
│  │              │  │              │ │
│  │  Consumer    │  │  Pending     │ │
│  │              │  │  Request     │ │
│  └──────────────┘  └──────────────┘ │
│                                      │
└──────────────────────────────────────┘
```

**Navigation:** Each button leads to its respective module

---

### **2. Pending Request Screen**

```
┌──────────────────────────────────────┐
│  < Pending Requests                  │
├──────────────────────────────────────┤
│                ⟲ Refresh             │
│                                      │
│  ┌──────────────────────────────────┐│
│  │ [S] Business Name Inc.           ││
│  │     Contact: John Smith           │
│  │     Email: john@business.com      │
│  │     Phone: +92-300-1234567        │
│  │              [View KYC] ▶          │
│  └──────────────────────────────────┘│
│                                      │
│  ┌──────────────────────────────────┐│
│  │ [T] Tech Solutions Ltd.          ││
│  │     Contact: Ahmed Ali            │
│  │     Email: ahmed@tech.com         │
│  │     Phone: +92-321-9876543        │
│  │              [View KYC] ▶          │
│  └──────────────────────────────────┘│
│                                      │
│  No more pending requests            │
│                                      │
└──────────────────────────────────────┘
```

---

### **3. KYC Details Screen**

```
┌──────────────────────────────────────┐
│  < KYC Details                       │
├──────────────────────────────────────┤
│  ┌──────────────────────────────────┐│
│  │  Business Name Inc.              ││
│  │  Status: PENDING                 ││
│  └──────────────────────────────────┘│
│                                      │
│  Contact Information                 │
│  ├─ Name: John Smith                 │
│  ├─ Email: john@business.com         │
│  ├─ Primary: +92-300-1234567         │
│  └─ Secondary: +92-300-7654321       │
│                                      │
│  Business Information                │
│  ├─ Business: Business Name Inc.     │
│  ├─ Location: Karachi                │
│  ├─ Website: www.business.com        │
│  └─ Description: Supplies widgets    │
│                                      │
│  KYC/Registration Details            │
│  ├─ CNIC: 12345-6789012-3            │
│  ├─ NTN: 123456-7                    │
│  └─ STN: 1234567890                  │
│                                      │
│  ┌──────────────┬──────────────────┐ │
│  │ ✅ Accept    │    ❌ Reject     │ │
│  └──────────────┴──────────────────┘ │
└──────────────────────────────────────┘
```

**Actions:**
- Accept → Approval success → Redirect to list
- Reject → Confirmation → Rejection success → Back to list

---

### **4. Supplier List Screen**

```
┌──────────────────────────────────────┐
│  < Suppliers                         │
├──────────────────────────────────────┤
│                ⟲ Refresh             │
│                                      │
│  ┌──────────────────────────────────┐│
│  │ [B] Business Name Inc.           ││
│  │     Contact: John Smith           │
│  │     Email: john@business.com      │
│  │     Location: Karachi             │
│  │              [Details] ▶          │
│  └──────────────────────────────────┘│
│                                      │
│  ┌──────────────────────────────────┐│
│  │ [T] Tech Solutions Ltd.          ││
│  │     Contact: Ahmed Ali            │
│  │     Email: ahmed@tech.com         │
│  │     Location: Lahore              │
│  │              [Details] ▶          │
│  └──────────────────────────────────┘│
│                                      │
│  No more suppliers                   │
│                                      │
└──────────────────────────────────────┘
```

---

### **5. Supplier Details Screen**

```
┌──────────────────────────────────────┐
│  < Supplier Details                  │
├──────────────────────────────────────┤
│  ┌──────────────────────────────────┐│
│  │  Business Name Inc.              ││
│  │  Status: APPROVED                ││
│  └──────────────────────────────────┘│
│                                      │
│  Business Information                │
│  ├─ Business: Business Name Inc.     │
│  ├─ Location: Karachi                │
│  ├─ Website: www.business.com        │
│  └─ Description: Supplies widgets    │
│                                      │
│  Contact Information                 │
│  ├─ Authorized Person: John Smith    │
│  ├─ Email: john@business.com         │
│  ├─ Phone: +92-300-1234567           │
│  └─ Secondary: +92-300-7654321       │
│                                      │
│  Supplier Actions                    │
│  ┌──────────────────────────────────┐│
│  │ 📋 Pending RFQs                  │ │
│  └──────────────────────────────────┘│
│  ┌──────────────────────────────────┐│
│  │ ✅ View Completed Orders         │ │
│  └──────────────────────────────────┘│
│  ┌──────────────────────────────────┐│
│  │ 📧 Contact This Supplier         │ │
│  └──────────────────────────────────┘│
└──────────────────────────────────────┘
```

**Action Buttons:**
1. **Pending RFQs** → Shows dialog with hardcoded RFQs
2. **View Completed Orders** → Shows dialog with hardcoded orders
3. **Contact This Supplier** → Shows dialog with name & email

---

### **6. Investor Screen**

```
┌──────────────────────────────────────┐
│  < Investors                         │
├──────────────────────────────────────┤
│                ⟲ Refresh             │
│                                      │
│  ┌──────────────────────────────────┐│
│  │ [M] Mustakim Corporation         ││
│  │     Location: Karachi, Pakistan   │
│  │     Capacity: PKR 10 Million      │
│  │     Status: Active                │
│  │              [View] ▶             │
│  └──────────────────────────────────┘│
│                                      │
│  ┌──────────────────────────────────┐│
│  │ [Z] Zen Corporation              ││
│  │     Location: Lahore, Pakistan    │
│  │     Capacity: PKR 15 Million      │
│  │     Status: Active                │
│  │              [View] ▶             │
│  └──────────────────────────────────┘│
│                                      │
└──────────────────────────────────────┘
```

---

### **7. Investor Details Dialog**

```
┌──────────────────────────────────────┐
│  Investor Details                    │
├──────────────────────────────────────┤
│  Name: Mustakim Corporation          │
│  Email: info@mustakim-corp.com       │
│  Phone: +92 (300) 1234567            │
│  Location: Karachi, Pakistan         │
│  Investment Capacity: PKR 10 Million │
│  Website: www.mustakim-corp.com      │
│  Established: 2010                   │
│  Status: Active                      │
│                                      │
│  Description:                        │
│  Leading investment corporation      │
│  in textile and manufacturing        │
│  sector                              │
│                                      │
│              [Close]                 │
└──────────────────────────────────────┘
```

---

### **8. Consumer List Screen**

```
┌──────────────────────────────────────┐
│  < Consumers                         │
├──────────────────────────────────────┤
│  ┌──────────────────────────────────┐│
│  │ 🔍 Search consumers...           │ │
│  └──────────────────────────────────┘│
│                                      │
│  ┌──────────────────────────────────┐│
│  │ [J] John Customer                ││
│  │     Email: john@email.com         │
│  │     Status: Approved              │
│  │              [⋮]                  │
│  └──────────────────────────────────┘│
│                  ↓ (Menu)
│               • View Details
│               • Delete
│                                      │
│  ┌──────────────────────────────────┐│
│  │ [A] Ahmed Buyer                  ││
│  │     Email: ahmed@email.com        │
│  │     Status: Pending               │
│  │              [⋮]                  │
│  └──────────────────────────────────┘│
│                                      │
└──────────────────────────────────────┘
```

---

### **9. Consumer Details Dialog**

```
┌──────────────────────────────────────┐
│  Consumer Details                    │
├──────────────────────────────────────┤
│  Name: John Customer                 │
│  Email: john@email.com               │
│  Phone: +92-300-1234567              │
│  Location: Islamabad                 │
│  Status: Approved                    │
│  Registered On: 26/1/2026            │
│                                      │
│              [Close]                 │
└──────────────────────────────────────┘
```

---

### **10. RFQ Details Dialog**

```
┌──────────────────────────────────────┐
│  Pending RFQs                        │
├──────────────────────────────────────┤
│  ┌──────────────────────────────────┐│
│  │ RFQ001 - Electronics Components  ││
│  │ Quantity: 1000 units              │
│  │ Deadline: 2024-02-15              │
│  │ Status: Pending                   │
│  └──────────────────────────────────┘│
│                                      │
│  ┌──────────────────────────────────┐│
│  │ RFQ002 - Industrial Machinery     ││
│  │ Quantity: 500 units               │
│  │ Deadline: 2024-02-20              │
│  │ Status: Pending                   │
│  └──────────────────────────────────┘│
│                                      │
│              [Close]                 │
└──────────────────────────────────────┘
```

---

### **11. Completed Orders Dialog**

```
┌──────────────────────────────────────┐
│  Completed Orders                    │
├──────────────────────────────────────┤
│  ┌──────────────────────────────────┐│
│  │ Order #ORD001                    ││
│  │ Product: Steel Plates             │
│  │ Quantity: 5000 kg                 │
│  │ Completed: 2024-01-20             │
│  │ Amount: PKR 250,000               │
│  └──────────────────────────────────┘│
│                                      │
│  ┌──────────────────────────────────┐│
│  │ Order #ORD002                    ││
│  │ Product: Plastic Components       │
│  │ Quantity: 2000 units              │
│  │ Completed: 2024-01-15             │
│  │ Amount: PKR 120,000               │
│  └──────────────────────────────────┘│
│                                      │
│              [Close]                 │
└──────────────────────────────────────┘
```

---

### **12. Contact Supplier Dialog**

```
┌──────────────────────────────────────┐
│  Contact Supplier                    │
├──────────────────────────────────────┤
│  Supplier Name: John Smith           │
│                                      │
│  Email: john@business.com            │
│                                      │
│  Tap the email below to copy it      │
│                                      │
│        [Copy Email]    [Close]       │
└──────────────────────────────────────┘
```

---

## 🔄 User Flow Diagram

```
┌─────────────────┐
│  Admin Login    │
│  Screen         │
└────────┬────────┘
         │
         ▼
┌─────────────────────────┐
│  Admin Welcome Screen   │
│  (4 Buttons)            │
└──┬──┬──┬─────────────┬──┘
   │  │  │             │
   │  │  │             ├─────────────────────┐
   │  │  │             │                     │
   │  │  │      ┌──────▼─────────┐          │
   │  │  │      │ Consumer Module│          │
   │  │  │      │ - Search       │          │
   │  │  │      │ - View Details │          │
   │  │  │      │ - Delete       │          │
   │  │  │      └────────────────┘          │
   │  │  │                                  │
   │  │  │      ┌──────────────────┐       │
   │  │  └─────▶│ Investor Module  │       │
   │  │         │ - 2 Hardcoded    │       │
   │  │         │ - View Details   │       │
   │  │         └──────────────────┘       │
   │  │                                    │
   │  │      ┌──────────────────────┐     │
   │  └─────▶│ Supplier Module      │     │
   │         │ - List Suppliers     │     │
   │         │ - View Details       │     │
   │         │ - RFQs/Orders/Email  │     │
   │         └──────────────────────┘     │
   │                                      │
   │      ┌────────────────────────────┐ │
   └─────▶│ Pending Request Module     │ │
          │ - List Pending             │ │
          │ - Review KYC               │ │
          │ - Approve/Reject           │ │
          └────────────────────────────┘ │
                                         │
                  ┌──────────────────────┘
                  │
                  ▼
           ┌─────────────────┐
           │  Database       │
           │  Operations     │
           └─────────────────┘
```

---

## 📊 Data Flow

### **Approval Workflow**
```
┌────────────────────────┐
│ Supplier Signs Up      │
│ (Status: Pending)      │
└───────────┬────────────┘
            │
            ▼
┌────────────────────────┐
│ Appears in Pending     │
│ Request List           │
└───────────┬────────────┘
            │
            ├─ Admin clicks "View KYC"
            │
            ▼
┌────────────────────────┐
│ Shows Full KYC Details │
└───────────┬────────────┘
            │
        ┌───┴───┐
        │       │
   Accept│       │Reject
        │       │
        ▼       ▼
    ┌─────┐  ┌────────┐
    │ Approve│Reject │
    │ Status  │Status  │
    │Approved │Rejected│
    └────┬─┘  └────┬───┘
         │        │
         ▼        ▼
   (Updates DB) (Updates DB)
         │        │
         ▼        ▼
 Can Login   Cannot Login
 Appears in  Removed from
 Supplier    Pending List
 List
```

---

## ✨ Feature Summary Table

| Feature | Module | Status | Type |
|---------|--------|--------|------|
| Welcome Screen | Admin | ✅ | UI |
| Pending List | Pending Request | ✅ | Database |
| KYC View | Pending Request | ✅ | Database |
| Approve | Pending Request | ✅ | Database |
| Reject | Pending Request | ✅ | Database |
| Supplier List | Supplier | ✅ | Database |
| Supplier Details | Supplier | ✅ | Database |
| Pending RFQs | Supplier | ✅ | Hardcoded |
| Completed Orders | Supplier | ✅ | Hardcoded |
| Contact Info | Supplier | ✅ | Database |
| Investor List | Investor | ✅ | Hardcoded |
| Investor Details | Investor | ✅ | Hardcoded |
| Consumer List | Consumer | ✅ | Database |
| Consumer Search | Consumer | ✅ | Database |
| Consumer View | Consumer | ✅ | Database |
| Consumer Delete | Consumer | ✅ | Database |
| Logout | Global | ✅ | Auth |

---

**This visual guide helps understand the complete admin panel structure and flow!**
