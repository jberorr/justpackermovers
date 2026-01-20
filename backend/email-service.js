// ╔════════════════════════════════════════════════════════════╗
// ║  Email Service Configuration - Using Environment Variables ║
// ║  Replaces hardcoded SMTP settings with secure env vars      ║
// ╚════════════════════════════════════════════════════════════╝

const nodemailer = require('nodemailer');

/**
 * Create SMTP transporter using environment variables
 * Supports both PHPMailer-compatible SMTP and direct nodemailer config
 */
const createEmailTransporter = () => {
  // Validate required SMTP environment variables
  const requiredEnvVars = ['SMTP_HOST', 'SMTP_PORT', 'SMTP_USER', 'SMTP_PASSWORD'];
  const missingVars = requiredEnvVars.filter(v => !process.env[v]);
  
  if (missingVars.length > 0) {
    console.warn(`⚠️  Email configuration incomplete. Missing: ${missingVars.join(', ')}`);
    console.warn('Email functionality will be disabled.');
    return null;
  }

  const transporter = nodemailer.createTransport({
    host: process.env.SMTP_HOST,
    port: parseInt(process.env.SMTP_PORT || '587'),
    secure: process.env.SMTP_PORT === '465', // Use TLS for 587, SSL for 465
    auth: {
      user: process.env.SMTP_USER,
      pass: process.env.SMTP_PASSWORD,
    },
    // Connection pooling for better performance
    pool: {
      maxConnections: 5,
      maxMessages: 100,
      rateDelta: 4000, // ms
      rateLimit: 14, // messages per rateDelta
    },
  });

  return transporter;
};

/**
 * Send OTP Email with security headers
 * @param {string} recipient - Email address to send to
 * @param {string} otp - One-time password
 * @param {string} name - User's name
 * @returns {Promise<boolean>}
 */
const sendOTPEmail = async (recipient, otp, name) => {
  const transporter = createEmailTransporter();
  
  if (!transporter) {
    console.error('Email transporter not configured');
    return false;
  }

  try {
    const mailOptions = {
      from: `${process.env.SMTP_FROM_NAME || 'JUST Packers'} <${process.env.SMTP_FROM_EMAIL}>`,
      to: recipient,
      subject: 'Your One-Time Password (OTP) - JUST Packers & Movers',
      html: generateOTPEmailHTML(name, otp),
      text: `Your OTP is: ${otp}. Valid for 10 minutes.`,
      headers: {
        'X-Priority': '1 (Highest)',
        'X-MSMail-Priority': 'High',
        'Importance': 'high',
      },
    };

    const info = await transporter.sendMail(mailOptions);
    console.log(`✅ OTP email sent to ${recipient}. Message ID: ${info.messageId}`);
    return true;
  } catch (error) {
    console.error(`❌ Failed to send OTP email to ${recipient}:`, error.message);
    return false;
  }
};

/**
 * Send Booking Confirmation Email
 */
const sendBookingConfirmationEmail = async (recipient, bookingData) => {
  const transporter = createEmailTransporter();
  
  if (!transporter) {
    return false;
  }

  try {
    const mailOptions = {
      from: `${process.env.SMTP_FROM_NAME || 'JUST Packers'} <${process.env.SMTP_FROM_EMAIL}>`,
      to: recipient,
      subject: `Booking Confirmed - ${bookingData.bookingNumber}`,
      html: generateBookingConfirmationHTML(bookingData),
      headers: {
        'X-Priority': '1 (Highest)',
      },
    };

    const info = await transporter.sendMail(mailOptions);
    console.log(`✅ Booking confirmation email sent to ${recipient}`);
    return true;
  } catch (error) {
    console.error(`❌ Failed to send booking confirmation to ${recipient}:`, error.message);
    return false;
  }
};

/**
 * Generate styled HTML for OTP email
 */
const generateOTPEmailHTML = (name, otp) => {
  const domain = process.env.DOMAIN || 'https://saipackerindia.com';
  
  return `
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>OTP Verification</title>
  <style>
    body { font-family: Arial, sans-serif; line-height: 1.6; color: #333; }
    .container { max-width: 600px; margin: 0 auto; padding: 20px; }
    .header { background: linear-gradient(135deg, #E53935, #F44336); color: white; padding: 30px; text-align: center; border-radius: 8px 8px 0 0; }
    .header h1 { margin: 0; font-size: 28px; }
    .content { background: #f9f9f9; padding: 30px; border-radius: 0 0 8px 8px; }
    .otp-box { background: #fff; border: 2px solid #E53935; border-radius: 8px; padding: 20px; text-align: center; margin: 20px 0; }
    .otp-code { font-size: 48px; font-weight: bold; letter-spacing: 5px; color: #E53935; font-family: 'Courier New', monospace; }
    .otp-expiry { color: #666; font-size: 14px; margin-top: 10px; }
    .footer { background: #f0f0f0; padding: 20px; text-align: center; font-size: 12px; color: #666; border-top: 1px solid #ddd; }
    .button { display: inline-block; background: #E53935; color: white; padding: 10px 30px; text-decoration: none; border-radius: 5px; margin-top: 15px; }
    .security-notice { background: #FFF3E0; border-left: 4px solid #FF9800; padding: 10px; margin-top: 20px; font-size: 12px; }
  </style>
</head>
<body>
  <div class="container">
    <div class="header">
      <h1>🔐 Verify Your Identity</h1>
      <p>One-Time Password (OTP) Verification</p>
    </div>
    
    <div class="content">
      <p>Hello <strong>${name}</strong>,</p>
      
      <p>Your OTP for JUST Packers & Movers is:</p>
      
      <div class="otp-box">
        <div class="otp-code">${otp}</div>
        <div class="otp-expiry">Valid for 10 minutes only</div>
      </div>
      
      <p>Enter this code on the verification page to complete your login.</p>
      
      <a href="${domain}" class="button">Visit Our Website</a>
      
      <div class="security-notice">
        <strong>🔒 Security Notice:</strong> Never share this OTP with anyone. JUST Packers & Movers will never ask for your OTP via email or phone.
      </div>
    </div>
    
    <div class="footer">
      <p>© 2026 JUST Packers & Movers. All rights reserved.</p>
      <p>This is an automated email. Please do not reply to this message.</p>
      <p><a href="${domain}">Visit us</a> | <a href="${domain}/privacy">Privacy Policy</a> | <a href="${domain}/terms">Terms of Service</a></p>
    </div>
  </div>
</body>
</html>
  `;
};

/**
 * Generate HTML for booking confirmation email
 */
const generateBookingConfirmationHTML = (bookingData) => {
  const domain = process.env.DOMAIN || 'https://saipackerindia.com';
  
  return `
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>Booking Confirmation</title>
  <style>
    body { font-family: Arial, sans-serif; line-height: 1.6; color: #333; }
    .container { max-width: 600px; margin: 0 auto; padding: 20px; }
    .header { background: linear-gradient(135deg, #E53935, #F44336); color: white; padding: 30px; text-align: center; border-radius: 8px 8px 0 0; }
    .content { background: #f9f9f9; padding: 30px; }
    .booking-details { background: white; border: 1px solid #ddd; border-radius: 8px; padding: 20px; margin: 20px 0; }
    .detail-row { display: flex; justify-content: space-between; padding: 10px 0; border-bottom: 1px solid #f0f0f0; }
    .detail-row:last-child { border-bottom: none; }
    .label { font-weight: bold; color: #666; }
    .value { color: #333; }
    .button { display: inline-block; background: #E53935; color: white; padding: 12px 30px; text-decoration: none; border-radius: 5px; margin-top: 20px; }
    .footer { background: #f0f0f0; padding: 20px; text-align: center; font-size: 12px; color: #666; border-top: 1px solid #ddd; border-radius: 0 0 8px 8px; }
  </style>
</head>
<body>
  <div class="container">
    <div class="header">
      <h1>✅ Booking Confirmed!</h1>
      <p>Your moving service booking has been successfully submitted</p>
    </div>
    
    <div class="content">
      <div class="booking-details">
        <div class="detail-row">
          <span class="label">Booking Number:</span>
          <span class="value"><strong>${bookingData.bookingNumber}</strong></span>
        </div>
        <div class="detail-row">
          <span class="label">Service:</span>
          <span class="value">${bookingData.serviceName || 'N/A'}</span>
        </div>
        <div class="detail-row">
          <span class="label">Status:</span>
          <span class="value">Pending Confirmation</span>
        </div>
        <div class="detail-row">
          <span class="label">Amount:</span>
          <span class="value">₹${bookingData.totalAmount || '0.00'}</span>
        </div>
      </div>
      
      <p>Our team will review your booking and contact you within 24 hours to confirm the details and provide a final quote.</p>
      
      <a href="${domain}/my-bookings" class="button">View Your Booking</a>
    </div>
    
    <div class="footer">
      <p>© 2026 JUST Packers & Movers. All rights reserved.</p>
      <p>Questions? <a href="mailto:${process.env.SMTP_FROM_EMAIL}">Contact us</a></p>
    </div>
  </div>
</body>
</html>
  `;
};

/**
 * Send Admin Booking Notification
 * Notifies admin email when a new booking is created
 * @param {Object} bookingData - Complete booking information
 * @param {Object} customerData - Customer details
 * @returns {Promise<boolean>}
 */
const sendAdminBookingNotification = async (bookingData, customerData) => {
  // Use Gmail credentials if available, otherwise fallback to SMTP
  let transporter;
  
  if (process.env.ADMIN_BOOKING_EMAIL && process.env.ADMIN_BOOKING_EMAIL_PASSWORD) {
    // Use Gmail for admin notifications
    transporter = nodemailer.createTransport({
      service: 'gmail',
      auth: {
        user: process.env.ADMIN_BOOKING_EMAIL,
        pass: process.env.ADMIN_BOOKING_EMAIL_PASSWORD,
      },
      pool: {
        maxConnections: 5,
        maxMessages: 100,
      },
    });
  } else {
    transporter = createEmailTransporter();
  }

  if (!transporter) {
    console.error('Admin email transporter not configured');
    return false;
  }

  try {
    const adminEmail = process.env.ADMIN_BOOKING_EMAIL || 'admin@saipackerindia.com';
    
    const mailOptions = {
      from: process.env.ADMIN_BOOKING_EMAIL || process.env.SMTP_FROM_EMAIL,
      to: adminEmail,
      subject: `🆕 NEW BOOKING - ${bookingData.bookingNumber} - ${customerData.name}`,
      html: generateAdminBookingNotificationHTML(bookingData, customerData),
      headers: {
        'X-Priority': '1 (Highest)',
        'X-MSMail-Priority': 'High',
        'Importance': 'high',
      },
    };

    const info = await transporter.sendMail(mailOptions);
    console.log(`✅ Admin booking notification sent to ${adminEmail}. Message ID: ${info.messageId}`);
    return true;
  } catch (error) {
    console.error(`❌ Failed to send admin booking notification:`, error.message);
    return false;
  }
};

/**
 * Generate HTML for admin booking notification email
 */
const generateAdminBookingNotificationHTML = (bookingData, customerData) => {
  const domain = process.env.DOMAIN || 'https://saipackerindia.com';
  
  const itemsList = (bookingData.items || []).map(item => 
    `<tr>
      <td style="padding: 8px; border-bottom: 1px solid #eee;">${item.name || 'Item'}</td>
      <td style="padding: 8px; border-bottom: 1px solid #eee; text-align: center;">${item.quantity || 0}</td>
      <td style="padding: 8px; border-bottom: 1px solid #eee; text-align: right;">₹${item.price || '0'}</td>
    </tr>`
  ).join('');

  return `
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>New Booking Notification</title>
  <style>
    body { font-family: Arial, sans-serif; line-height: 1.6; color: #333; }
    .container { max-width: 800px; margin: 0 auto; padding: 20px; }
    .header { background: linear-gradient(135deg, #1976D2, #1565C0); color: white; padding: 30px; text-align: center; border-radius: 8px 8px 0 0; }
    .header h1 { margin: 0; font-size: 28px; }
    .header p { margin: 10px 0 0 0; font-size: 18px; }
    .content { background: #f9f9f9; padding: 30px; }
    .section { background: white; border: 1px solid #ddd; border-radius: 8px; padding: 20px; margin: 20px 0; }
    .section-title { background: #E53935; color: white; padding: 10px; margin: -20px -20px 20px -20px; border-radius: 8px 8px 0 0; font-weight: bold; }
    .detail-row { display: grid; grid-template-columns: 150px 1fr; padding: 10px 0; border-bottom: 1px solid #f0f0f0; }
    .detail-row:last-child { border-bottom: none; }
    .label { font-weight: bold; color: #666; }
    .value { color: #333; }
    .items-table { width: 100%; border-collapse: collapse; margin-top: 10px; }
    .items-table th { background: #f5f5f5; padding: 10px; text-align: left; border-bottom: 2px solid #ddd; font-weight: bold; }
    .footer { background: #f0f0f0; padding: 20px; text-align: center; font-size: 12px; color: #666; border-top: 1px solid #ddd; border-radius: 0 0 8px 8px; }
    .action-button { display: inline-block; background: #1976D2; color: white; padding: 12px 30px; text-decoration: none; border-radius: 5px; margin-top: 15px; }
    .alert { background: #FFF3E0; border-left: 4px solid #FF9800; padding: 15px; margin: 20px 0; }
  </style>
</head>
<body>
  <div class="container">
    <div class="header">
      <h1>🆕 NEW BOOKING RECEIVED</h1>
      <p>Booking #${bookingData.bookingNumber}</p>
    </div>
    
    <div class="content">
      <!-- Customer Information -->
      <div class="section">
        <div class="section-title">📋 CUSTOMER INFORMATION</div>
        <div class="detail-row">
          <span class="label">Name:</span>
          <span class="value"><strong>${customerData.name || 'N/A'}</strong></span>
        </div>
        <div class="detail-row">
          <span class="label">Email:</span>
          <span class="value">${customerData.email || 'N/A'}</span>
        </div>
        <div class="detail-row">
          <span class="label">Phone:</span>
          <span class="value">${customerData.phone || 'N/A'}</span>
        </div>
        <div class="detail-row">
          <span class="label">Booking Date:</span>
          <span class="value">${new Date(bookingData.createdAt).toLocaleString() || 'N/A'}</span>
        </div>
      </div>

      <!-- Address Information -->
      <div class="section">
        <div class="section-title">📍 LOCATION DETAILS</div>
        <div class="detail-row">
          <span class="label">From:</span>
          <span class="value">${bookingData.fromAddress || 'N/A'}</span>
        </div>
        <div class="detail-row">
          <span class="label">To:</span>
          <span class="value">${bookingData.toAddress || 'N/A'}</span>
        </div>
        <div class="detail-row">
          <span class="label">Shifting Date:</span>
          <span class="value">${bookingData.shiftingDate || 'N/A'}</span>
        </div>
        <div class="detail-row">
          <span class="label">Survey Date:</span>
          <span class="value">${bookingData.surveyDate || 'N/A'}</span>
        </div>
      </div>

      <!-- Service Details -->
      <div class="section">
        <div class="section-title">🔧 SERVICE DETAILS</div>
        <div class="detail-row">
          <span class="label">Service:</span>
          <span class="value"><strong>${bookingData.serviceName || 'N/A'}</strong></span>
        </div>
        <div class="detail-row">
          <span class="label">Items Quantity:</span>
          <span class="value">${(bookingData.items || []).length} items</span>
        </div>
        <div class="detail-row">
          <span class="label">Total Amount:</span>
          <span class="value"><strong style="color: #E53935; font-size: 18px;">₹${bookingData.totalAmount || '0.00'}</strong></span>
        </div>
      </div>

      <!-- Items List -->
      ${itemsList ? `
      <div class="section">
        <div class="section-title">📦 ITEMS BOOKED</div>
        <table class="items-table">
          <thead>
            <tr>
              <th>Item Description</th>
              <th style="text-align: center;">Quantity</th>
              <th style="text-align: right;">Estimated Value</th>
            </tr>
          </thead>
          <tbody>
            ${itemsList}
          </tbody>
        </table>
      </div>
      ` : ''}

      <!-- Action Alert -->
      <div class="alert">
        <strong>⚡ ACTION REQUIRED:</strong> Review booking details and contact customer within 24 hours to confirm the service and provide a final quote.
      </div>

      <!-- Action Button -->
      <center>
        <a href="${domain}/admin/bookings/${bookingData.id}" class="action-button">View Full Booking Details</a>
      </center>
    </div>
    
    <div class="footer">
      <p>© 2026 JUST Packers & Movers. All rights reserved.</p>
      <p>This is an automated notification email. Booking ID: ${bookingData.bookingNumber}</p>
    </div>
  </div>
</body>
</html>
  `;
};

/**
 * Get email transporter for direct usage
 */
const getEmailTransporter = () => {
  return createEmailTransporter();
};

// Export email service functions
module.exports = {
  createEmailTransporter,
  sendOTPEmail,
  sendBookingConfirmationEmail,
  sendAdminBookingNotification,
  getEmailTransporter,
  generateOTPEmailHTML,
  generateBookingConfirmationHTML,
  generateAdminBookingNotificationHTML,
};
