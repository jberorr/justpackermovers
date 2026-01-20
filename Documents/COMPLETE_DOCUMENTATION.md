# Complete Technical Documentation - Just Packers & Movers

**⚠️ SECURITY:** Credentials are in `.env` (NOT in documentation). This file contains technical structure only.

---

## Database Documentation

### Database Schema

#### users Table
```sql
CREATE TABLE users (
  id INT PRIMARY KEY AUTO_INCREMENT,
  phone VARCHAR(15) UNIQUE NOT NULL,
  email VARCHAR(100),
  name VARCHAR(100),
  password_hash VARCHAR(255),
  otp_code VARCHAR(6),
  otp_expires_at DATETIME,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);
```

#### bookings Table
```sql
CREATE TABLE bookings (
  id INT PRIMARY KEY AUTO_INCREMENT,
  user_id INT NOT NULL,
  booking_id VARCHAR(20) UNIQUE,
  service_type VARCHAR(50),
  status VARCHAR(20) DEFAULT 'pending',
  pickup_address TEXT,
  delivery_address TEXT,
  shift_date DATE,
  shift_time VARCHAR(10),
  survey_date DATE,
  survey_time VARCHAR(10),
  notes TEXT,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (user_id) REFERENCES users(id)
);
```

#### booking_goods Table
```sql
CREATE TABLE booking_goods (
  id INT PRIMARY KEY AUTO_INCREMENT,
  booking_id INT NOT NULL,
  good_id INT NOT NULL,
  quantity INT DEFAULT 1,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (booking_id) REFERENCES bookings(id),
  FOREIGN KEY (good_id) REFERENCES goods(id)
);
```

#### goods Table
```sql
CREATE TABLE goods (
  id INT PRIMARY KEY AUTO_INCREMENT,
  name VARCHAR(100) NOT NULL,
  description TEXT,
  category VARCHAR(50),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
```

---

## Backend API Reference

### Base URL
```
Production: https://[your-render-service].render.com
Development: http://localhost:3000
```

### Health Check

**Endpoint:** `GET /api/health`

**Response:**
```json
{
  "status": "Backend is running",
  "database": "Connected"
}
```

---

## Authentication Endpoints

### Send OTP

**Endpoint:** `POST /api/auth/send-otp`

**Request:**
```json
{
  "phone": "+919876543210"
}
```

**Response (Success):**
```json
{
  "message": "OTP sent successfully",
  "otp_expires_in": 600
}
```

---

### Verify OTP

**Endpoint:** `POST /api/auth/verify-otp`

**Request:**
```json
{
  "phone": "+919876543210",
  "otp": "123456"
}
```

**Response (Success):**
```json
{
  "message": "OTP verified successfully",
  "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
  "user": {
    "id": 1,
    "phone": "+919876543210",
    "name": "John Doe"
  }
}
```

---

## Booking Endpoints

### Create Booking

**Endpoint:** `POST /api/bookings`

**Headers:**
```
Authorization: Bearer {token}
Content-Type: application/json
```

**Request:**
```json
{
  "service_type": "Domestic",
  "pickup_address": "123 Main St, City",
  "delivery_address": "456 Oak Ave, City",
  "shift_date": "2024-02-15",
  "shift_time": "10:00 AM",
  "survey_date": "2024-02-14",
  "survey_time": "02:00 PM",
  "goods": [
    { "good_id": 1, "quantity": 2 }
  ]
}
```

**Response:**
```json
{
  "message": "Booking created successfully",
  "booking": {
    "id": 1,
    "booking_id": "JPM20240215001",
    "status": "pending",
    "shift_date": "2024-02-15"
  }
}
```

---

### Get User Bookings

**Endpoint:** `GET /api/bookings`

**Headers:**
```
Authorization: Bearer {token}
```

**Response:**
```json
{
  "message": "Bookings retrieved successfully",
  "bookings": [...]
}
```

---

## Goods Endpoints

### Get All Goods

**Endpoint:** `GET /api/goods`

**Response:**
```json
{
  "goods": [
    { "id": 1, "name": "Bed", "category": "Furniture" },
    { "id": 2, "name": "Sofa", "category": "Furniture" }
  ]
}
```

---

## Email Configuration

### Email Service Functions

1. **Send OTP Email**
   - Called during login
   - 6-digit code, 10-minute expiry

2. **Send Booking Confirmation**
   - Called after booking created
   - Sends booking details to customer

3. **Send Admin Notification**
   - Called after booking created
   - Alerts admin of new booking

### Email Types
- SMTP for outbound
- Gmail for admin notifications

---

## Environment Variables

### Required Variables Structure
```
NODE_ENV=production
PORT=3000
DB_HOST=[database-host]
DB_PORT=3306
DB_USER=[database-user]
DB_PASSWORD=[database-password]
DB_NAME=[database-name]
JWT_SECRET=[random-string]
CORS_ORIGIN=[your-domains]
SMTP_HOST=[smtp-host]
SMTP_PORT=587
SMTP_USER=[email]
SMTP_PASSWORD=[password]
```

**All credentials in `.env` file (NOT in code)**

---

## Render.com Architecture

### Deployment Structure
```
Render.com
├── MySQL Database (managed)
└── Backend Service (Node.js)
    ├── Runtime: Node.js
    ├── Start: node server.js
    └── URL: https://[service].render.com
```

---

## API Response Codes

| Code | Meaning |
|------|---------|
| 200 | Success |
| 201 | Created |
| 400 | Bad Request |
| 401 | Unauthorized |
| 404 | Not Found |
| 500 | Server Error |

---

## Troubleshooting

### Database Connection Issues
- Check `.env` credentials
- Verify MySQL is running
- Check port 3306 access

### Backend Won't Start
- Check build logs
- Verify package.json
- Look for syntax errors

### Email Not Sending
- Verify SMTP credentials
- Check email addresses
- Ensure port 587 open

### API Not Responding
- Check service is running
- Verify API URL in app
- Check CORS settings

---

## Security Checklist

- [ ] Credentials in `.env`
- [ ] `.env` in `.gitignore`
- [ ] `NODE_ENV=production`
- [ ] SSL/HTTPS enabled
- [ ] Strong database password
- [ ] Long JWT_SECRET
- [ ] No console logs with secrets
- [ ] CORS restricted
- [ ] Regular backups

---

## Status

**Ready**: ✅ Code complete  
**Database**: ✅ Schema ready  
**Deployment**: ⏳ Waiting for Render credentials  

**Last Updated**: January 21, 2026
