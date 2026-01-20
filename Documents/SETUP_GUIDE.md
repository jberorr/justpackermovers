# Setup Guide - Just Packers & Movers Backend

Complete step-by-step guide to build locally and deploy to Render.com

---

## Table of Contents

1. [Local Build Setup](#local-build-setup)
2. [Build Locally](#build-locally)
3. [Create Deployment Package](#create-deployment-package)
4. [Render.com Deployment](#rendercom-deployment)
5. [Configuration](#configuration)
6. [Testing](#testing)
7. [Troubleshooting](#troubleshooting)

---

## Local Build Setup

### Prerequisites

**On Your Computer:**
- Windows/Mac/Linux
- Node.js v18.x or higher
- npm v9.x or higher
- ~500 MB disk space
- Internet connection

**On Render.com:**
- Active account
- MySQL database created
- Backend service created

### Verify Node.js

```powershell
node --version
npm --version
```

Expected: `v18.x.x` and `9.x.x`+

---

## Build Locally

### Step 1: Prepare Backend Folder

Navigate to backend directory:
```bash
cd "D:\Anil Bhaiya\Just Packer Mover\backend"
```

Verify files exist:
- ✓ server.js
- ✓ package.json
- ✓ email-service.js
- ✓ otp_routes.js
- ✓ .env (UPDATE WITH YOUR CREDENTIALS)

### Step 2: Update .env File

Edit `.env` with your Render credentials:

```
NODE_ENV=production
PORT=3000
DOMAIN=https://[your-render-service].render.com

DB_HOST=[render-mysql-host]
DB_PORT=3306
DB_USER=[your-db-user]
DB_PASSWORD=[your-db-password]
DB_NAME=[your-db-name]

JWT_SECRET=[long-random-string]
JWT_EXPIRY=30d

CORS_ORIGIN=https://[your-domain],http://localhost:3000

SMTP_HOST=[your-smtp]
SMTP_PORT=587
SMTP_USER=[your-email]
SMTP_PASSWORD=[your-password]
```

### Step 3: Install Dependencies

```powershell
npm install
```

**What happens:**
- Downloads 127 packages
- Creates node_modules/ (100+ MB)
- Time: 5-10 minutes

**Expected output:**
```
added 127 packages in 2s
```

### Step 4: Test Locally

```bash
npm start
```

Should show:
```
Server running on port 3000
Database connected
```

Press `Ctrl+C` to stop

---

## Create Deployment Package

### Step 1: Create ZIP

```powershell
cd "D:\Anil Bhaiya\Just Packer Mover"

# Remove old ZIP if exists
if(Test-Path backend-production.zip) { 
  Remove-Item backend-production.zip -Force 
}

# Create new ZIP
Compress-Archive -Path "backend\*" -DestinationPath backend-production.zip -Force

# Verify
Get-Item backend-production.zip | Select-Object Name, Length
```

**Expected:** ~2 MB ZIP file

### What's Inside
```
backend-production.zip
├── server.js (updated with your config)
├── package.json
├── email-service.js
├── otp_routes.js
├── .env (YOUR CREDENTIALS - keep secure!)
└── node_modules/ (all dependencies)
```

---

## Render.com Deployment

### Step 1: Prepare Render

Before deployment, you need:

1. **MySQL Database**
   - ✓ Created on Render
   - ✓ Schema imported
   - ✓ Host, user, password noted

2. **Backend Service**
   - ✓ Created on Render
   - ✓ Node.js selected
   - ✓ Build command: `npm install`
   - ✓ Start command: `node server.js`

### Step 2: Upload Code

**Option A: GitHub (Recommended)**
1. Create GitHub repo
2. Upload backend/ folder
3. Connect Render to GitHub
4. Automatic deployment on push

**Option B: Manual Upload**
1. Go to Render service
2. Upload backend-production.zip
3. Extract on server

### Step 3: Set Environment Variables in Render

1. Go to Service settings
2. Click: Environment
3. Add variables from your `.env`:
   - NODE_ENV
   - PORT
   - DB_HOST
   - DB_USER
   - DB_PASSWORD
   - DB_NAME
   - JWT_SECRET
   - CORS_ORIGIN
   - SMTP settings

### Step 4: Deploy

1. Click: Deploy
2. Wait for build (2-5 minutes)
3. Check logs for errors
4. Service URL: `https://[service].render.com`

---

## Configuration

### .env Variables Explained

```
# Server Configuration
NODE_ENV=production         # Use 'development' for testing
PORT=3000                   # Render uses 3000
DOMAIN=https://...          # Your Render service URL

# Database (Render MySQL)
DB_HOST=mysql.render.com    # Render MySQL host
DB_PORT=3306                # Standard MySQL port
DB_USER=admin               # Your MySQL user
DB_PASSWORD=****            # Your MySQL password
DB_NAME=jpm                 # Your database name

# Authentication
JWT_SECRET=very-long-random-string-here-make-it-long
JWT_EXPIRY=30d

# CORS Settings
CORS_ORIGIN=https://yourdomain.com,http://localhost:3000

# Email (SMTP)
SMTP_HOST=mail.domain.com
SMTP_PORT=587
SMTP_USER=admin@domain.com
SMTP_PASSWORD=****
```

**⚠️ SECURITY:** Never commit `.env` to Git!

---

## Testing

### Test 1: Health Check

```
GET https://[your-render-service].render.com/api/health

Expected Response:
{
  "status": "Backend is running",
  "database": "Connected"
}
```

### Test 2: Send OTP

```
POST https://[your-render-service].render.com/api/auth/send-otp

Body:
{
  "phone": "+919876543210"
}

Expected:
{
  "message": "OTP sent successfully"
}
```

### Test 3: Get Goods

```
GET https://[your-render-service].render.com/api/goods

Expected:
[
  { "id": 1, "name": "Bed", ... },
  { "id": 2, "name": "Sofa", ... }
]
```

---

## Troubleshooting

### Database Connection Failed

**Symptom:** Health check shows "database": "Failed"

**Solutions:**
1. Verify Render MySQL is running
2. Check credentials in `.env` are correct
3. Ensure database exists
4. Test connection manually

### Service Won't Start

**Symptom:** Build fails or service crashes

**Solutions:**
1. Check Render logs
2. Verify package.json is correct
3. Look for syntax errors
4. Check start command

### Emails Not Sending

**Symptom:** OTP not received

**Solutions:**
1. Verify SMTP credentials
2. Check email address is correct
3. Ensure port 587 is open
4. Check email logs

### API Returns 404

**Symptom:** Endpoints return not found

**Solutions:**
1. Verify service is running
2. Check API URL in Flutter app
3. Verify CORS is configured
4. Test health endpoint first

---

## Production Checklist

Before Going Live:

- [ ] Render MySQL created
- [ ] Database schema imported
- [ ] Backend service created
- [ ] All environment variables set
- [ ] Health check works
- [ ] All endpoints tested
- [ ] Email sending verified
- [ ] SSL/HTTPS working (automatic on Render)
- [ ] Flutter app updated with API URL
- [ ] Database backups configured
- [ ] Monitoring enabled

---

## Update Flutter App

**In Flutter:**

```dart
// lib/config.dart
const String API_URL = 'https://[your-render-service].render.com';
```

Rebuild Flutter app with new API URL.

---

**Status:** ⏳ Waiting for Render credentials  
**Last Updated:** January 21, 2026
