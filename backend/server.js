// ╔════════════════════════════════════════════════════════════╗
// ║  JUST Packer & Movers - Express.js Server                ║
// ║  Complete Backend with Database Connection & API Routes  ║
// ╚════════════════════════════════════════════════════════════╝

const express = require('express');
const mysql = require('mysql2/promise');
const cors = require('cors');
const bodyParser = require('body-parser');
const dotenv = require('dotenv');
const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');
const emailService = require('./email-service');

// Load environment variables
dotenv.config();

const app = express();
const PORT = process.env.PORT || 5000;

// ═══════════════════════════════════════════════════════════════
// MIDDLEWARE
// ═══════════════════════════════════════════════════════════════

// CORS configuration - Environment-aware
const allowedOrigins = process.env.CORS_ORIGIN 
  ? process.env.CORS_ORIGIN.split(',').map(url => url.trim())
  : ['http://localhost:3000', 'http://localhost:19006', 'http://localhost:19007'];

app.use(cors({
  origin: function (origin, callback) {
    // Allow requests without origin (mobile apps, Postman, etc.)
    if (!origin) {
      callback(null, true);
      return;
    }

    // Production: Check against allowed origins
    if (process.env.NODE_ENV === 'production') {
      if (allowedOrigins.some(allowed => origin.includes(allowed))) {
        callback(null, true);
      } else {
        console.warn(`⚠️  CORS blocked: ${origin}`);
        callback(new Error('Not allowed by CORS'));
      }
    } else {
      // Development: Allow localhost and 127.0.0.1
      if (origin.includes('localhost') || origin.includes('127.0.0.1')) {
        callback(null, true);
      } else {
        callback(new Error('Not allowed by CORS'));
      }
    }
  },
  credentials: true,
  methods: ['GET', 'POST', 'PUT', 'PATCH', 'DELETE', 'OPTIONS'],
  allowedHeaders: ['Content-Type', 'Authorization']
}));
app.use(bodyParser.json({ limit: '50mb' }));
app.use(bodyParser.urlencoded({ limit: '50mb', extended: true }));

// Request logging middleware
app.use((req, res, next) => {
  console.log(`[${new Date().toISOString()}] ${req.method} ${req.path}`);
  next();
});

// ═══════════════════════════════════════════════════════════════
// DATABASE CONNECTION POOL
// ═══════════════════════════════════════════════════════════════

const pool = mysql.createPool({
  host: process.env.DB_HOST || 'localhost',
  user: process.env.DB_USER || 'root',
  password: process.env.DB_PASSWORD || '',
  database: process.env.DB_NAME || 'just_packer_mover',
  port: process.env.DB_PORT || 3306,
  waitForConnections: true,
  connectionLimit: 10,
  queueLimit: 0,
  enableKeepAlive: true,
});

// Test database connection
pool.getConnection()
  .then(conn => {
    console.log('✅ MySQL Database connected successfully');
    console.log(`Database: ${process.env.DB_NAME || 'just_packer_mover'}`);
    console.log(`Host: ${process.env.DB_HOST || 'localhost'}`);
    conn.release();
  })
  .catch(err => {
    console.error('❌ Database connection failed:', err);
    process.exit(1);
  });

// ═══════════════════════════════════════════════════════════════
// AUTHENTICATION MIDDLEWARE
// ═══════════════════════════════════════════════════════════════

const authenticateToken = (req, res, next) => {
  const authHeader = req.headers['authorization'];
  const token = authHeader && authHeader.split(' ')[1];

  if (!token) {
    return res.status(401).json({ success: false, message: 'No token provided' });
  }

  try {
    const decoded = jwt.verify(token, process.env.JWT_SECRET || 'your-secret-key');
    req.user = decoded;
    next();
  } catch (err) {
    return res.status(403).json({ success: false, message: 'Invalid token' });
  }
};

// ═══════════════════════════════════════════════════════════════
// HELPER FUNCTIONS
// ═══════════════════════════════════════════════════════════════

// Generate JWT Token
function generateToken(userId, email) {
  return jwt.sign(
    { userId, email },
    process.env.JWT_SECRET || 'your-secret-key',
    { expiresIn: '30d' }
  );
}

// Hash password
async function hashPassword(password) {
  return bcrypt.hash(password, 10);
}

// Verify password
async function verifyPassword(password, hash) {
  return bcrypt.compare(password, hash);
}

// ═══════════════════════════════════════════════════════════════
// ROUTES - USER AUTHENTICATION
// ═══════════════════════════════════════════════════════════════

// Register user
app.post('/api/users/register', async (req, res) => {
  const { email, phone, full_name, password } = req.body;

  try {
    // Validate input
    if (!email || !phone || !full_name || !password) {
      return res.status(400).json({
        success: false,
        message: 'All fields are required'
      });
    }

    const conn = await pool.getConnection();

    // Check if user exists
    const [existingUser] = await conn.query(
      'SELECT user_id FROM users WHERE email = ?',
      [email]
    );

    if (existingUser.length > 0) {
      conn.release();
      return res.status(409).json({
        success: false,
        message: 'Email already registered'
      });
    }

    // Hash password
    const hashedPassword = await hashPassword(password);

    // Generate user number
    const userNumber = `USER-${Date.now()}`;

    // Insert user
    const [result] = await conn.query(
      'INSERT INTO users (user_number, email, phone, full_name, password_hash, is_active, is_verified) VALUES (?, ?, ?, ?, ?, 1, 0)',
      [userNumber, email, phone, full_name, hashedPassword]
    );

    conn.release();

    const token = generateToken(result.insertId, email);

    return res.status(201).json({
      success: true,
      message: 'User registered successfully',
      user: {
        user_id: result.insertId,
        user_number: userNumber,
        email,
        phone,
        full_name,
        token
      },
      token
    });
  } catch (error) {
    console.error('Register error:', error);
    return res.status(500).json({
      success: false,
      message: 'Registration failed',
      error: error.message
    });
  }
});

// Login user
app.post('/api/users/login', async (req, res) => {
  const { email, password } = req.body;

  try {
    if (!email || !password) {
      return res.status(400).json({
        success: false,
        message: 'Email and password are required'
      });
    }

    const conn = await pool.getConnection();

    // Get user
    const [users] = await conn.query(
      'SELECT * FROM users WHERE email = ?',
      [email]
    );

    if (users.length === 0) {
      conn.release();
      return res.status(401).json({
        success: false,
        message: 'Invalid email or password'
      });
    }

    const user = users[0];

    // Verify password
    const passwordMatch = await verifyPassword(password, user.password_hash);

    if (!passwordMatch) {
      conn.release();
      return res.status(401).json({
        success: false,
        message: 'Invalid email or password'
      });
    }

    // Update last login
    await conn.query(
      'UPDATE users SET last_login = NOW() WHERE user_id = ?',
      [user.user_id]
    );

    conn.release();

    const token = generateToken(user.user_id, user.email);

    return res.status(200).json({
      success: true,
      message: 'Login successful',
      user: {
        user_id: user.user_id,
        user_number: user.user_number,
        email: user.email,
        phone: user.phone,
        full_name: user.full_name,
        profile_image: user.profile_image,
        is_verified: user.is_verified
      },
      token
    });
  } catch (error) {
    console.error('Login error:', error);
    return res.status(500).json({
      success: false,
      message: 'Login failed',
      error: error.message
    });
  }
});

// ═══════════════════════════════════════════════════════════════
// ROUTES - USER PROFILE
// ═══════════════════════════════════════════════════════════════

// Get user profile
app.get('/api/users/:userId', authenticateToken, async (req, res) => {
  const { userId } = req.params;

  try {
    const conn = await pool.getConnection();

    const [users] = await conn.query(
      'SELECT user_id, user_number, email, phone, full_name, profile_image, is_verified, registration_date FROM users WHERE user_id = ?',
      [userId]
    );

    conn.release();

    if (users.length === 0) {
      return res.status(404).json({
        success: false,
        message: 'User not found'
      });
    }

    return res.status(200).json({
      success: true,
      user: users[0]
    });
  } catch (error) {
    console.error('Get profile error:', error);
    return res.status(500).json({
      success: false,
      message: 'Error fetching profile',
      error: error.message
    });
  }
});

// Update user profile
app.patch('/api/users/:userId', authenticateToken, async (req, res) => {
  const { userId } = req.params;
  const { full_name, phone, profile_image } = req.body;

  try {
    // Verify user is updating their own profile
    if (req.user.userId != userId) {
      return res.status(403).json({
        success: false,
        message: 'Unauthorized'
      });
    }

    const conn = await pool.getConnection();

    // Build update query
    let updateFields = [];
    let updateValues = [];

    if (full_name !== undefined) {
      updateFields.push('full_name = ?');
      updateValues.push(full_name);
    }

    if (phone !== undefined) {
      updateFields.push('phone = ?');
      updateValues.push(phone);
    }

    if (profile_image !== undefined) {
      updateFields.push('profile_image = ?');
      updateValues.push(profile_image);
    }

    if (updateFields.length === 0) {
      conn.release();
      return res.status(400).json({
        success: false,
        message: 'No fields to update'
      });
    }

    updateValues.push(userId);

    const query = `UPDATE users SET ${updateFields.join(', ')} WHERE user_id = ?`;
    await conn.query(query, updateValues);

    // Get updated user
    const [users] = await conn.query(
      'SELECT user_id, user_number, email, phone, full_name, profile_image, is_verified FROM users WHERE user_id = ?',
      [userId]
    );

    conn.release();

    return res.status(200).json({
      success: true,
      message: 'Profile updated successfully',
      user: users[0]
    });
  } catch (error) {
    console.error('Update profile error:', error);
    return res.status(500).json({
      success: false,
      message: 'Error updating profile',
      error: error.message
    });
  }
});

// Update username
app.patch('/api/users/:userId/username', authenticateToken, async (req, res) => {
  const { userId } = req.params;
  const { full_name } = req.body;

  try {
    if (!full_name) {
      return res.status(400).json({
        success: false,
        message: 'Full name is required'
      });
    }

    if (req.user.userId != userId) {
      return res.status(403).json({
        success: false,
        message: 'Unauthorized'
      });
    }

    const conn = await pool.getConnection();

    await conn.query(
      'UPDATE users SET full_name = ? WHERE user_id = ?',
      [full_name, userId]
    );

    const [users] = await conn.query(
      'SELECT user_id, user_number, full_name, email, phone, user_type, is_active, is_verified, profile_image, registration_date, last_login FROM users WHERE user_id = ?',
      [userId]
    );

    conn.release();

    return res.status(200).json({
      success: true,
      message: 'Username updated successfully',
      user: users[0]
    });
  } catch (error) {
    console.error('Update username error:', error);
    return res.status(500).json({
      success: false,
      message: 'Error updating username',
      error: error.message
    });
  }
});

// Update email
app.patch('/api/users/:userId/email', authenticateToken, async (req, res) => {
  const { userId } = req.params;
  const { email } = req.body;

  try {
    if (!email) {
      return res.status(400).json({
        success: false,
        message: 'Email is required'
      });
    }

    if (req.user.userId != userId) {
      return res.status(403).json({
        success: false,
        message: 'Unauthorized'
      });
    }

    const conn = await pool.getConnection();

    // Check if email already exists
    const [existingUsers] = await conn.query(
      'SELECT user_id FROM users WHERE email = ? AND user_id != ?',
      [email, userId]
    );

    if (existingUsers.length > 0) {
      conn.release();
      return res.status(409).json({
        success: false,
        message: 'Email already in use'
      });
    }

    await conn.query(
      'UPDATE users SET email = ?, is_verified = 0 WHERE user_id = ?',
      [email, userId]
    );

    const [users] = await conn.query(
      'SELECT user_id, user_number, full_name, email, phone, user_type, is_active, is_verified, profile_image, registration_date, last_login FROM users WHERE user_id = ?',
      [userId]
    );

    conn.release();

    return res.status(200).json({
      success: true,
      message: 'Email updated successfully. Please verify your new email.',
      user: users[0]
    });
  } catch (error) {
    console.error('Update email error:', error);
    return res.status(500).json({
      success: false,
      message: 'Error updating email',
      error: error.message
    });
  }
});

// Update phone number
app.patch('/api/users/:userId/phone', authenticateToken, async (req, res) => {
  const { userId } = req.params;
  const { phone } = req.body;

  try {
    if (!phone) {
      return res.status(400).json({
        success: false,
        message: 'Phone number is required'
      });
    }

    if (req.user.userId != userId) {
      return res.status(403).json({
        success: false,
        message: 'Unauthorized'
      });
    }

    const conn = await pool.getConnection();

    await conn.query(
      'UPDATE users SET phone = ? WHERE user_id = ?',
      [phone, userId]
    );

    const [users] = await conn.query(
      'SELECT user_id, user_number, full_name, email, phone, user_type, is_active, is_verified, profile_image, registration_date, last_login FROM users WHERE user_id = ?',
      [userId]
    );

    conn.release();

    return res.status(200).json({
      success: true,
      message: 'Phone number updated successfully',
      user: users[0]
    });
  } catch (error) {
    console.error('Update phone error:', error);
    return res.status(500).json({
      success: false,
      message: 'Error updating phone',
      error: error.message
    });
  }
});

// ═══════════════════════════════════════════════════════════════
// ROUTES - BOOKINGS
// ═══════════════════════════════════════════════════════════════

// Create booking
app.post('/api/bookings', authenticateToken, async (req, res) => {
  const { user_id, service_id, total_amount, additional_notes, items, addresses, scheduling } = req.body;

  try {
    const conn = await pool.getConnection();

    // Get user details for email notification
    const [userRows] = await conn.query('SELECT email, name FROM users WHERE user_id = ?', [user_id]);
    const userEmail = userRows[0]?.email || '';
    const userName = userRows[0]?.name || 'Customer';

    // Generate booking number
    const bookingNumber = `BKG-${Date.now()}`;

    // Insert booking
    const [result] = await conn.query(
      'INSERT INTO bookings (booking_number, user_id, service_id, total_amount, additional_notes, booking_status, payment_status, booking_date) VALUES (?, ?, ?, ?, ?, "pending", "unpaid", NOW())',
      [bookingNumber, user_id, service_id, total_amount, additional_notes]
    );

    const bookingId = result.insertId;

    // Insert booking items
    if (items && Array.isArray(items)) {
      for (const item of items) {
        await conn.query(
          'INSERT INTO booking_items (booking_id, category_id, item_name, quantity) VALUES (?, ?, ?, ?)',
          [bookingId, item.category_id, item.item_name, item.quantity]
        );
      }
    }

    // Insert addresses
    if (addresses && Array.isArray(addresses)) {
      for (const address of addresses) {
        await conn.query(
          'INSERT INTO addresses (booking_id, address_type, full_address, street_address, city, state, postal_code, country) VALUES (?, ?, ?, ?, ?, ?, ?, ?)',
          [bookingId, address.address_type, address.full_address, address.street_address, address.city, address.state, address.postal_code, address.country]
        );
      }
    }

    // Insert scheduling
    if (scheduling) {
      await conn.query(
        'INSERT INTO scheduling (booking_id, shifting_date, shifting_time, survey_date, survey_time) VALUES (?, ?, ?, ?, ?)',
        [bookingId, scheduling.shifting_date, scheduling.shifting_time, scheduling.survey_date, scheduling.survey_time]
      );
    }

    conn.release();

    // Prepare booking data for admin notification
    const bookingDataForAdmin = {
      id: bookingId,
      bookingNumber,
      serviceName: service_id, // Can be enhanced to get actual service name
      totalAmount: total_amount,
      fromAddress: addresses?.[0]?.full_address || 'N/A',
      toAddress: addresses?.[1]?.full_address || 'N/A',
      shiftingDate: scheduling?.shifting_date || 'N/A',
      surveyDate: scheduling?.survey_date || 'N/A',
      items: items || [],
      createdAt: new Date(),
    };

    const customerDataForAdmin = {
      name: userName,
      email: userEmail,
      phone: 'N/A', // Can be added to request if available
    };

    // Send admin booking notification (non-blocking)
    emailService.sendAdminBookingNotification(bookingDataForAdmin, customerDataForAdmin)
      .catch(err => console.error('Failed to send admin booking notification:', err));

    // Send customer booking confirmation email (non-blocking)
    emailService.sendBookingConfirmationEmail(userEmail, bookingDataForAdmin)
      .catch(err => console.error('Failed to send booking confirmation email:', err));

    return res.status(201).json({
      success: true,
      message: 'Booking created successfully',
      booking: {
        booking_id: bookingId,
        booking_number: bookingNumber,
        user_id,
        service_id,
        total_amount,
        booking_status: 'pending',
        payment_status: 'unpaid'
      }
    });
  } catch (error) {
    console.error('Create booking error:', error);
    return res.status(500).json({
      success: false,
      message: 'Error creating booking',
      error: error.message
    });
  }
});

// Get user bookings
app.get('/api/users/:userId/bookings', authenticateToken, async (req, res) => {
  const { userId } = req.params;

  try {
    if (req.user.userId != userId) {
      return res.status(403).json({
        success: false,
        message: 'Unauthorized'
      });
    }

    const conn = await pool.getConnection();

    const [bookings] = await conn.query(
      `SELECT b.booking_id, b.booking_number, b.service_id, b.total_amount, 
              b.booking_status, b.payment_status, b.booking_date
       FROM bookings b 
       WHERE b.user_id = ? 
       ORDER BY b.booking_date DESC`,
      [userId]
    );

    // Get details for each booking
    const bookingsWithDetails = await Promise.all(bookings.map(async (booking) => {
      const [items] = await conn.query(
        'SELECT * FROM booking_items WHERE booking_id = ?',
        [booking.booking_id]
      );

      const [addresses] = await conn.query(
        'SELECT * FROM addresses WHERE booking_id = ?',
        [booking.booking_id]
      );

      const [scheduling] = await conn.query(
        'SELECT * FROM scheduling WHERE booking_id = ?',
        [booking.booking_id]
      );

      return {
        ...booking,
        items,
        addresses,
        scheduling: scheduling[0] || null
      };
    }));

    conn.release();

    return res.status(200).json({
      success: true,
      bookings: bookingsWithDetails
    });
  } catch (error) {
    console.error('Get bookings error:', error);
    return res.status(500).json({
      success: false,
      message: 'Error fetching bookings',
      error: error.message
    });
  }
});

// Get booking details
app.get('/api/bookings/:bookingId', authenticateToken, async (req, res) => {
  const { bookingId } = req.params;

  try {
    const conn = await pool.getConnection();

    const [bookings] = await conn.query(
      'SELECT * FROM bookings WHERE booking_id = ?',
      [bookingId]
    );

    if (bookings.length === 0) {
      conn.release();
      return res.status(404).json({
        success: false,
        message: 'Booking not found'
      });
    }

    const booking = bookings[0];

    // Verify ownership
    if (req.user.userId != booking.user_id) {
      conn.release();
      return res.status(403).json({
        success: false,
        message: 'Unauthorized'
      });
    }

    const [items] = await conn.query(
      'SELECT * FROM booking_items WHERE booking_id = ?',
      [bookingId]
    );

    const [addresses] = await conn.query(
      'SELECT * FROM addresses WHERE booking_id = ?',
      [bookingId]
    );

    const [scheduling] = await conn.query(
      'SELECT * FROM scheduling WHERE booking_id = ?',
      [bookingId]
    );

    conn.release();

    return res.status(200).json({
      success: true,
      booking: {
        ...booking,
        items,
        addresses,
        scheduling: scheduling[0] || null
      }
    });
  } catch (error) {
    console.error('Get booking error:', error);
    return res.status(500).json({
      success: false,
      message: 'Error fetching booking',
      error: error.message
    });
  }
});

// Update booking status
app.patch('/api/bookings/:bookingId/status', authenticateToken, async (req, res) => {
  const { bookingId } = req.params;
  const { booking_status, reason } = req.body;

  try {
    const conn = await pool.getConnection();

    // Verify ownership
    const [bookings] = await conn.query(
      'SELECT user_id FROM bookings WHERE booking_id = ?',
      [bookingId]
    );

    if (bookings.length === 0) {
      conn.release();
      return res.status(404).json({
        success: false,
        message: 'Booking not found'
      });
    }

    if (req.user.userId != bookings[0].user_id) {
      conn.release();
      return res.status(403).json({
        success: false,
        message: 'Unauthorized'
      });
    }

    await conn.query(
      'UPDATE bookings SET booking_status = ? WHERE booking_id = ?',
      [booking_status, bookingId]
    );

    // Log history
    await conn.query(
      'INSERT INTO booking_history (booking_id, old_status, new_status, change_reason, changed_date) VALUES (?, ?, ?, ?, NOW())',
      [bookingId, bookings[0].booking_status, booking_status, reason]
    );

    conn.release();

    return res.status(200).json({
      success: true,
      message: 'Booking status updated successfully'
    });
  } catch (error) {
    console.error('Update booking status error:', error);
    return res.status(500).json({
      success: false,
      message: 'Error updating booking status',
      error: error.message
    });
  }
});

// ═══════════════════════════════════════════════════════════════
// ROUTES - HEALTH CHECK
// ═══════════════════════════════════════════════════════════════

app.get('/api/health', (req, res) => {
  return res.status(200).json({
    success: true,
    message: 'Server is running',
    timestamp: new Date().toISOString()
  });
});

// ═══════════════════════════════════════════════════════════════
// ERROR HANDLING
// ═══════════════════════════════════════════════════════════════

app.use((err, req, res, next) => {
  console.error('Unhandled error:', err);
  return res.status(500).json({
    success: false,
    message: 'Internal server error',
    error: process.env.NODE_ENV === 'development' ? err.message : 'Unknown error'
  });
});

// 404 handler
app.use((req, res) => {
  return res.status(404).json({
    success: false,
    message: 'Route not found'
  });
});

// ═══════════════════════════════════════════════════════════════
// START SERVER
// ═══════════════════════════════════════════════════════════════

// Handle uncaught exceptions
process.on('uncaughtException', (err) => {
  console.error('Uncaught Exception:', err);
});

// Handle unhandled promise rejections
process.on('unhandledRejection', (reason, promise) => {
  console.error('Unhandled Rejection at:', promise, 'reason:', reason);
});

const server = app.listen(PORT, () => {
  console.log('╔════════════════════════════════════════════════════════════╗');
  console.log('║  JUST Packer & Movers - Backend Server                   ║');
  console.log('╚════════════════════════════════════════════════════════════╝');
  console.log(`✅ Server running on http://localhost:${PORT}`);
  console.log(`📊 API Base: http://localhost:${PORT}/api`);
  console.log(`🔗 Health Check: http://localhost:${PORT}/api/health`);
  console.log('');
});

// Keep server running
server.timeout = 0;

module.exports = app;
