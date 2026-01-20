// ╔════════════════════════════════════════════════════════════╗
// ║  OTP Routes - Complete Backend Implementation             ║
// ║  Express.js/Node.js OTP Management with MySQL            ║
// ║  Uses environment variables for SMTP configuration        ║
// ╚════════════════════════════════════════════════════════════╝

const express = require('express');
const router = express.Router();
const mysql = require('mysql2/promise');
const bcrypt = require('bcryptjs');
const emailService = require('./email-service');

// Database pool (from your connection setup)
const pool = require('../config/database');

// ═══════════════════════════════════════════════════════════════
// EMAIL TEMPLATES
// ═══════════════════════════════════════════════════════════════

function getEmailTemplate(otpCode, validityMinutes, verificationType) {
    const templates = {
        email: `
            <div style="font-family: Arial, sans-serif; max-width: 600px; margin: 0 auto;">
                <div style="background: linear-gradient(135deg, #667eea 0%, #764ba2 100%); color: white; padding: 30px; text-align: center; border-radius: 10px 10px 0 0;">
                    <h1 style="margin: 0;">JUST Packer & Movers</h1>
                    <p style="margin: 10px 0 0 0;">Email Verification</p>
                </div>
                <div style="background: #f9f9f9; padding: 30px; border-radius: 0 0 10px 10px;">
                    <p style="font-size: 16px; color: #333;">Hello,</p>
                    <p style="font-size: 16px; color: #333;">Thank you for signing up! Your One-Time Password (OTP) for email verification is:</p>
                    
                    <div style="background: white; padding: 20px; margin: 20px 0; text-align: center; border-radius: 8px; border: 2px solid #667eea;">
                        <p style="font-size: 12px; color: #999; margin: 0 0 10px 0;">Your OTP Code</p>
                        <p style="font-size: 48px; font-weight: bold; color: #667eea; letter-spacing: 8px; margin: 0;">${otpCode}</p>
                    </div>
                    
                    <div style="background: #fff3cd; border-left: 4px solid #ffc107; padding: 15px; margin: 20px 0; border-radius: 4px;">
                        <p style="margin: 0; color: #856404; font-size: 14px;">
                            <strong>⏱️ Valid for ${validityMinutes} minutes</strong><br>
                            This OTP will expire and cannot be reused.
                        </p>
                    </div>
                    
                    <p style="font-size: 14px; color: #666; margin: 20px 0;">
                        <strong>🔒 Security Notice:</strong> We will never ask for your OTP via phone or email. Never share this code with anyone.
                    </p>
                    
                    <hr style="border: none; border-top: 1px solid #ddd; margin: 20px 0;">
                    
                    <p style="font-size: 12px; color: #999; margin: 10px 0;">
                        Didn't request this? You can safely ignore this email.
                    </p>
                    <p style="font-size: 12px; color: #999; margin: 10px 0;">
                        © 2026 JUST Packer & Movers. All rights reserved.
                    </p>
                </div>
            </div>
        `,
        password_reset: `
            <div style="font-family: Arial, sans-serif; max-width: 600px; margin: 0 auto;">
                <div style="background: linear-gradient(135deg, #f093fb 0%, #f5576c 100%); color: white; padding: 30px; text-align: center; border-radius: 10px 10px 0 0;">
                    <h1 style="margin: 0;">JUST Packer & Movers</h1>
                    <p style="margin: 10px 0 0 0;">Password Reset Request</p>
                </div>
                <div style="background: #f9f9f9; padding: 30px; border-radius: 0 0 10px 10px;">
                    <p style="font-size: 16px; color: #333;">Hello,</p>
                    <p style="font-size: 16px; color: #333;">You requested to reset your password. Your One-Time Password (OTP) is:</p>
                    
                    <div style="background: white; padding: 20px; margin: 20px 0; text-align: center; border-radius: 8px; border: 2px solid #f5576c;">
                        <p style="font-size: 12px; color: #999; margin: 0 0 10px 0;">Your OTP Code</p>
                        <p style="font-size: 48px; font-weight: bold; color: #f5576c; letter-spacing: 8px; margin: 0;">${otpCode}</p>
                    </div>
                    
                    <div style="background: #fee; border-left: 4px solid #f5576c; padding: 15px; margin: 20px 0; border-radius: 4px;">
                        <p style="margin: 0; color: #721c24; font-size: 14px;">
                            <strong>⚠️ Security Alert:</strong> Valid for ${validityMinutes} minutes only.
                        </p>
                    </div>
                    
                    <p style="font-size: 14px; color: #666; margin: 20px 0;">
                        If you didn't request a password reset, please secure your account immediately and contact support.
                    </p>
                    
                    <hr style="border: none; border-top: 1px solid #ddd; margin: 20px 0;">
                    
                    <p style="font-size: 12px; color: #999; margin: 10px 0;">
                        © 2026 JUST Packer & Movers. All rights reserved.
                    </p>
                </div>
            </div>
        `
    };
    
    return templates[verificationType] || templates.email;
}

// ═══════════════════════════════════════════════════════════════
// RATE LIMITING MIDDLEWARE
// ═══════════════════════════════════════════════════════════════

// In-memory store (use Redis for production)
const otpAttempts = new Map();

function checkRateLimit(email, operation) {
    const key = `${email}:${operation}`;
    const now = Date.now();
    const userData = otpAttempts.get(key) || { count: 0, resetTime: now + 3600000 }; // 1 hour
    
    if (now > userData.resetTime) {
        userData.count = 0;
        userData.resetTime = now + 3600000;
    }
    
    if (userData.count >= 5) {
        return { allowed: false, message: 'Too many attempts. Try again later.' };
    }
    
    userData.count++;
    otpAttempts.set(key, userData);
    return { allowed: true };
}

// ═══════════════════════════════════════════════════════════════
// 1. GENERATE AND SEND OTP
// ═══════════════════════════════════════════════════════════════

router.post('/api/otp/generate', async (req, res) => {
    const connection = await pool.getConnection();
    
    try {
        const { email, user_id, verification_type, validity_minutes = 10 } = req.body;

        // Validate input
        if (!email || !verification_type) {
            return res.status(400).json({ 
                success: false, 
                message: 'Email and verification type are required' 
            });
        }

        // Rate limiting
        const rateLimit = checkRateLimit(email, 'generate');
        if (!rateLimit.allowed) {
            return res.status(429).json({ 
                success: false, 
                message: rateLimit.message 
            });
        }

        // Validate verification type
        const validTypes = ['email', 'phone', 'password_reset'];
        if (!validTypes.includes(verification_type)) {
            return res.status(400).json({ 
                success: false, 
                message: 'Invalid verification type' 
            });
        }

        // Call stored procedure
        await connection.query(
            'CALL sp_generate_otp(?, ?, ?, ?, @otp_code, @success, @message)',
            [email, user_id || null, verification_type, validity_minutes]
        );

        // Get output parameters
        const [outputParams] = await connection.query(
            'SELECT @otp_code AS otp_code, @success AS success, @message AS message'
        );

        const { otp_code, success, message } = outputParams[0];

        if (!success) {
            return res.status(400).json({ 
                success: false, 
                message: message 
            });
        }

        // Send OTP via email
        try {
            await emailService.sendMail({
                from: `"JUST Packer & Movers" <${process.env.GMAIL_USER}>`,
                to: email,
                subject: `Your OTP for ${verification_type === 'password_reset' ? 'Password Reset' : 'Email Verification'}`,
                html: getEmailTemplate(otp_code, validity_minutes, verification_type),
            });
            
            console.log(`✉️ OTP email sent to ${email}`);
        } catch (emailError) {
            console.error('Email sending failed:', emailError);
            // Continue - OTP is in database even if email fails
        }

        // Log OTP for development/debugging
        if (process.env.NODE_ENV === 'development') {
            console.log(`🔐 OTP for ${email}: ${otp_code}`);
        }

        // Response
        res.status(200).json({
            success: true,
            // Only return OTP in development mode
            otp_code: process.env.NODE_ENV === 'development' ? otp_code : undefined,
            message: `OTP sent to ${email}`,
            expires_in_minutes: validity_minutes,
        });

    } catch (error) {
        console.error('Generate OTP error:', error);
        res.status(500).json({ 
            success: false, 
            message: 'Failed to generate OTP',
            error: process.env.NODE_ENV === 'development' ? error.message : undefined
        });
    } finally {
        connection.release();
    }
});

// ═══════════════════════════════════════════════════════════════
// 2. VERIFY OTP WITH ADVANCED LOGIC
// ═══════════════════════════════════════════════════════════════

router.post('/api/otp/verify-advanced', async (req, res) => {
    const connection = await pool.getConnection();
    
    try {
        const { email, otp_code, verification_type } = req.body;

        // Validate input
        if (!email || !otp_code || !verification_type) {
            return res.status(400).json({ 
                success: false, 
                message: 'Email, OTP code, and verification type are required' 
            });
        }

        // Rate limiting
        const rateLimit = checkRateLimit(email, 'verify');
        if (!rateLimit.allowed) {
            return res.status(429).json({ 
                success: false, 
                message: rateLimit.message 
            });
        }

        // Call verification stored procedure
        await connection.query(
            'CALL sp_verify_otp(?, ?, ?, @success, @user_id, @attempts_remaining, @message)',
            [email, otp_code, verification_type]
        );

        // Get output parameters
        const [outputParams] = await connection.query(
            'SELECT @success AS success, @user_id AS user_id, @attempts_remaining AS attempts_remaining, @message AS message'
        );

        const { success, user_id, attempts_remaining, message } = outputParams[0];

        if (!success) {
            return res.status(401).json({
                success: false,
                message: message,
                attempts_remaining: Math.max(0, attempts_remaining),
            });
        }

        // OTP verified successfully
        res.json({
            success: true,
            user_id: user_id,
            message: message,
            otp: {
                email: email,
                verification_type: verification_type,
                verified_at: new Date().toISOString(),
            }
        });

    } catch (error) {
        console.error('Verify OTP error:', error);
        res.status(500).json({ 
            success: false, 
            message: 'Failed to verify OTP',
            error: process.env.NODE_ENV === 'development' ? error.message : undefined
        });
    } finally {
        connection.release();
    }
});

// ═══════════════════════════════════════════════════════════════
// 3. GET OTP STATUS (without revealing code)
// ═══════════════════════════════════════════════════════════════

router.get('/api/otp/status', async (req, res) => {
    const connection = await pool.getConnection();
    
    try {
        const { email, type } = req.query;

        if (!email || !type) {
            return res.status(400).json({ 
                success: false, 
                message: 'Email and type parameters are required' 
            });
        }

        // Call status stored procedure
        await connection.query(
            'CALL sp_get_otp_status(?, ?, @is_active, @attempts_remaining, @expires_in_minutes, @message)',
            [email, type]
        );

        const [outputParams] = await connection.query(
            'SELECT @is_active AS is_active, @attempts_remaining AS attempts_remaining, @expires_in_minutes AS expires_in_minutes, @message AS message'
        );

        const { is_active, attempts_remaining, expires_in_minutes, message } = outputParams[0];

        res.json({
            success: true,
            is_active: Boolean(is_active),
            attempts_remaining: Math.max(0, attempts_remaining || 0),
            expires_in_minutes: Math.max(0, expires_in_minutes || 0),
            message: message,
        });

    } catch (error) {
        console.error('Get OTP status error:', error);
        res.status(500).json({ 
            success: false, 
            message: 'Failed to get OTP status',
            error: process.env.NODE_ENV === 'development' ? error.message : undefined
        });
    } finally {
        connection.release();
    }
});

// ═══════════════════════════════════════════════════════════════
// 4. INVALIDATE OTP
// ═══════════════════════════════════════════════════════════════

router.post('/api/otp/invalidate', async (req, res) => {
    const connection = await pool.getConnection();
    
    try {
        const { email, verification_type } = req.body;

        if (!email || !verification_type) {
            return res.status(400).json({ 
                success: false, 
                message: 'Email and verification type are required' 
            });
        }

        await connection.query(
            'CALL sp_invalidate_otp(?, ?, @success, @message)',
            [email, verification_type]
        );

        const [outputParams] = await connection.query(
            'SELECT @success AS success, @message AS message'
        );

        const { success, message } = outputParams[0];

        res.json({
            success: success,
            message: message,
        });

    } catch (error) {
        console.error('Invalidate OTP error:', error);
        res.status(500).json({ 
            success: false, 
            message: 'Failed to invalidate OTP',
            error: process.env.NODE_ENV === 'development' ? error.message : undefined
        });
    } finally {
        connection.release();
    }
});

// ═══════════════════════════════════════════════════════════════
// 5. VERIFY USER EMAIL (after successful OTP verification)
// ═══════════════════════════════════════════════════════════════

router.post('/api/users/:userId/verify-email', async (req, res) => {
    const connection = await pool.getConnection();
    
    try {
        const { userId } = req.params;
        const { email } = req.body;

        if (!userId || !email) {
            return res.status(400).json({ 
                success: false, 
                message: 'User ID and email are required' 
            });
        }

        await connection.query(
            'CALL sp_verify_user_email(?, ?, @success, @message)',
            [userId, email]
        );

        const [outputParams] = await connection.query(
            'SELECT @success AS success, @message AS message'
        );

        const { success, message } = outputParams[0];

        if (!success) {
            return res.status(400).json({ 
                success: false, 
                message: message 
            });
        }

        res.json({
            success: true,
            message: message,
        });

    } catch (error) {
        console.error('Verify user email error:', error);
        res.status(500).json({ 
            success: false, 
            message: 'Failed to verify user email',
            error: process.env.NODE_ENV === 'development' ? error.message : undefined
        });
    } finally {
        connection.release();
    }
});

// ═══════════════════════════════════════════════════════════════
// 6. PASSWORD RESET
// ═══════════════════════════════════════════════════════════════

router.post('/api/users/reset-password', async (req, res) => {
    const connection = await pool.getConnection();
    
    try {
        const { email, new_password } = req.body;

        if (!email || !new_password) {
            return res.status(400).json({ 
                success: false, 
                message: 'Email and new password are required' 
            });
        }

        // Validate password strength
        if (new_password.length < 8) {
            return res.status(400).json({ 
                success: false, 
                message: 'Password must be at least 8 characters long' 
            });
        }

        // Hash new password
        const passwordHash = await bcrypt.hash(new_password, 10);

        // Update password
        const [result] = await connection.query(
            'UPDATE users SET password_hash = ?, updated_at = NOW() WHERE email = ?',
            [passwordHash, email]
        );

        if (result.affectedRows === 0) {
            return res.status(400).json({ 
                success: false, 
                message: 'User not found' 
            });
        }

        res.json({
            success: true,
            message: 'Password reset successfully',
        });

    } catch (error) {
        console.error('Reset password error:', error);
        res.status(500).json({ 
            success: false, 
            message: 'Failed to reset password',
            error: process.env.NODE_ENV === 'development' ? error.message : undefined
        });
    } finally {
        connection.release();
    }
});

// ═══════════════════════════════════════════════════════════════
// CLEANUP ROUTE (for admin/cron job)
// ═══════════════════════════════════════════════════════════════

router.post('/api/admin/otp/cleanup', async (req, res) => {
    // Add authentication middleware here
    const connection = await pool.getConnection();
    
    try {
        await connection.query(
            'CALL sp_cleanup_expired_otps(@deleted, @message)'
        );

        const [outputParams] = await connection.query(
            'SELECT @deleted AS deleted, @message AS message'
        );

        res.json({
            success: true,
            deleted_count: outputParams[0].deleted,
            message: outputParams[0].message,
        });

    } catch (error) {
        console.error('OTP cleanup error:', error);
        res.status(500).json({ 
            success: false, 
            message: 'Failed to cleanup OTPs',
        });
    } finally {
        connection.release();
    }
});

module.exports = router;
