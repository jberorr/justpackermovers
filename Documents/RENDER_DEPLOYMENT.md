# Render.com Deployment Guide

Step-by-step guide to deploy Just Packers & Movers backend to Render.com

---

## Table of Contents

1. [Prerequisites](#prerequisites)
2. [Render.com Setup](#rendercom-setup)
3. [Database Setup](#database-setup)
4. [Backend Deployment](#backend-deployment)
5. [Configuration](#configuration)
6. [Testing](#testing)
7. [Troubleshooting](#troubleshooting)

---

## Prerequisites

### What You Need
- Render.com account ([create here](https://render.com))
- MySQL database (or use Render MySQL)
- Backend ZIP ready: `backend-production.zip`
- Environment variables configured

### Files Ready
- ✅ backend-production.zip (2 MB)
- ✅ Database schema
- ✅ package.json with all dependencies

---

## Render.com Setup

### Step 1: Create Account
1. Go to [render.com](https://render.com)
2. Sign up (free tier available)
3. Verify email

### Step 2: Create MySQL Database
1. Dashboard → New +
2. Select: MySQL
3. Name: `jpm-database`
4. Region: Choose closest to your location
5. Click: Create Database
6. Wait for initialization (5-10 minutes)

### Step 3: Database Credentials
After database is created, Render provides:
```
Host: [Your Render MySQL Host]
Port: 3306
Database: [Database name]
User: [Username]
Password: [Password]
Connection URL: mysql://[user]:[pass]@[host]:3306/[database]
```

**Save these credentials - you'll need them next**

### Step 4: Create Backend Service
1. Dashboard → New +
2. Select: Web Service
3. Connect to: GitHub or upload code
4. Choose: Node.js
5. Name: `jpm-backend`
6. Region: Same as database
7. Build command: `npm install`
8. Start command: `node server.js`
9. Click: Create Service

---

## Database Setup

### Step 1: Import Schema
1. Go to Render MySQL database
2. Click: Database connection
3. Use phpMyAdmin or command line:

```bash
mysql -h [host] -u [user] -p [database]
# Paste your database schema SQL here
```

### Step 2: Verify Tables
```sql
USE [database];
SHOW TABLES;
```

Expected tables:
- users
- bookings
- booking_goods
- goods
- otp_logs

---

## Backend Deployment

### Step 1: Prepare Backend
1. Extract: `backend-production.zip`
2. Update `.env` with Render credentials:

```
NODE_ENV=production
PORT=3000
DB_HOST=[Render MySQL Host]
DB_PORT=3306
DB_USER=[Your User]
DB_PASSWORD=[Your Password]
DB_NAME=[Your Database]
DOMAIN=https://[your-render-service].render.com
```

### Step 2: Upload to Render

**Option A: GitHub Integration (Recommended)**
1. Create GitHub repository
2. Upload backend code
3. Connect Render to GitHub
4. Automatic deployment on push

**Option B: Manual Upload**
1. In Render, choose "Public Git repository"
2. Provide GitHub repo URL
3. Or use `git push` to deploy

### Step 3: Environment Variables in Render
1. Go to Service settings
2. Click: Environment
3. Add variables:
   - NODE_ENV: production
   - DB_HOST: [value]
   - DB_USER: [value]
   - DB_PASSWORD: [value]
   - DB_NAME: [value]
   - DOMAIN: https://[your-service].render.com

### Step 4: Deploy
1. Click: Deploy
2. Wait for build (2-5 minutes)
3. Check logs for errors

---

## Configuration

### Update .env for Render

**Before:**
```
PORT=8080
DB_HOST=localhost
```

**After:**
```
PORT=3000
DB_HOST=mysql-container.render.com
```

### Important Changes
- Port changes from 8080 to 3000 (Render default)
- Database host changes to Render MySQL URL
- Domain becomes your Render service URL
- All credentials updated

---

## Testing

### Test 1: Health Check
```
GET https://[your-service].render.com/api/health

Expected:
{
  "status": "Backend is running",
  "database": "Connected"
}
```

### Test 2: OTP Endpoint
```
POST https://[your-service].render.com/api/auth/send-otp
Content-Type: application/json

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
GET https://[your-service].render.com/api/goods

Expected:
[
  { "id": 1, "name": "Bed", ... },
  { "id": 2, "name": "Sofa", ... }
]
```

---

## Troubleshooting

### Issue: "Cannot connect to database"

**Symptoms:**
- Health check fails
- Error: ECONNREFUSED

**Solutions:**
1. Verify Render MySQL is running
2. Check database credentials in `.env`
3. Ensure port 3306 is open
4. Test connection manually:
   ```bash
   mysql -h [host] -u [user] -p -D [database]
   ```

### Issue: "Service won't start"

**Symptoms:**
- Deployment shows error
- Build fails

**Solutions:**
1. Check logs in Render
2. Verify package.json is correct
3. Ensure start command is: `node server.js`
4. Check for syntax errors

### Issue: "Port 3000 already in use"

**Solutions:**
1. Change PORT in `.env` to different port (3001, 3002, etc.)
2. Redeploy
3. Update API URLs

### Issue: "Email not sending"

**Solutions:**
1. Verify SMTP credentials in `.env`
2. Check Gmail app password if using Gmail
3. Ensure port 587 is open for SMTP
4. Check email logs in backend

---

## URL Structure on Render

### Your API URL
```
https://[your-service].render.com
```

### Example Endpoints
```
Health:     https://jpm-backend.render.com/api/health
Auth:       https://jpm-backend.render.com/api/auth/send-otp
Bookings:   https://jpm-backend.render.com/api/bookings
Goods:      https://jpm-backend.render.com/api/goods
```

---

## Update Flutter App

Change API URL in Flutter:

```dart
// lib/config.dart
const String API_URL = 'https://[your-service].render.com';
```

Rebuild and deploy Flutter app.

---

## Production Checklist

Before going live:

- [ ] Render MySQL created and initialized
- [ ] Database schema imported
- [ ] Backend service deployed on Render
- [ ] All environment variables set
- [ ] Health check endpoint works
- [ ] Email sending verified
- [ ] Database backups configured
- [ ] SSL/HTTPS enabled (Render does this automatically)
- [ ] Flutter app updated with new API URL
- [ ] All endpoints tested

---

## Next Steps

1. Provide Render credentials (MySQL URL, service URL)
2. I'll update all configuration files
3. Backend will be ready to deploy
4. Test all endpoints
5. Go live!

---

**Render.com Benefits:**
- ✅ Auto SSL/HTTPS
- ✅ Automatic backups
- ✅ Easy scaling
- ✅ GitHub integration
- ✅ Environment variables UI
- ✅ Free tier available

---

**Status**: ⏳ Waiting for Render.com credentials  
**Last Updated**: January 21, 2026
