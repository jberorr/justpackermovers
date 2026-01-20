// ╔════════════════════════════════════════════════════════════╗
// ║  Email Configuration Verification Script                   ║
// ║  Run this to verify all email settings are correct         ║
// ╚════════════════════════════════════════════════════════════╝

const dotenv = require('dotenv');
const nodemailer = require('nodemailer');

// Load environment variables
dotenv.config();

// Color codes for console output
const colors = {
  reset: '\x1b[0m',
  bright: '\x1b[1m',
  green: '\x1b[32m',
  red: '\x1b[31m',
  yellow: '\x1b[33m',
  blue: '\x1b[34m',
  cyan: '\x1b[36m',
};

const log = {
  success: (msg) => console.log(`${colors.green}✅ ${msg}${colors.reset}`),
  error: (msg) => console.log(`${colors.red}❌ ${msg}${colors.reset}`),
  warning: (msg) => console.log(`${colors.yellow}⚠️  ${msg}${colors.reset}`),
  info: (msg) => console.log(`${colors.cyan}ℹ️  ${msg}${colors.reset}`),
  header: (msg) => console.log(`\n${colors.blue}${colors.bright}${msg}${colors.reset}`),
  divider: () => console.log('\n' + '═'.repeat(60) + '\n'),
};

/**
 * Test 1: Verify SMTP Configuration
 */
async function testSMTPConfig() {
  log.header('🔍 TEST 1: SMTP Configuration');

  const requiredVars = ['SMTP_HOST', 'SMTP_PORT', 'SMTP_USER', 'SMTP_PASSWORD'];
  let allPresent = true;

  for (const varName of requiredVars) {
    const value = process.env[varName];
    if (value) {
      const masked = varName.includes('PASSWORD') ? '*'.repeat(value.length) : value;
      log.success(`${varName}: ${masked}`);
    } else {
      log.error(`${varName}: NOT SET`);
      allPresent = false;
    }
  }

  return allPresent;
}

/**
 * Test 2: Verify Booking Email Configuration
 */
async function testBookingEmailConfig() {
  log.header('🔍 TEST 2: Booking Email Configuration');

  const requiredVars = ['BOOKING_EMAIL', 'BOOKING_EMAIL_PASSWORD'];
  let allPresent = true;

  for (const varName of requiredVars) {
    const value = process.env[varName];
    if (value) {
      const masked = varName.includes('PASSWORD') ? '*'.repeat(value.length) : value;
      log.success(`${varName}: ${masked}`);
    } else {
      log.error(`${varName}: NOT SET`);
      allPresent = false;
    }
  }

  return allPresent;
}

/**
 * Test 3: Verify Admin Email Configuration
 */
async function testAdminEmailConfig() {
  log.header('🔍 TEST 3: Admin Booking Email Configuration');

  const requiredVars = ['ADMIN_BOOKING_EMAIL', 'ADMIN_BOOKING_EMAIL_PASSWORD'];
  let allPresent = true;

  for (const varName of requiredVars) {
    const value = process.env[varName];
    if (value) {
      const masked = varName.includes('PASSWORD') ? '*'.repeat(value.length) : value;
      log.success(`${varName}: ${masked}`);
    } else {
      log.error(`${varName}: NOT SET`);
      allPresent = false;
    }
  }

  if (process.env.ADMIN_BOOKING_EMAIL?.includes('gmail.com')) {
    log.warning('Gmail detected - ensure using App Password, not regular password');
  }

  return allPresent;
}

/**
 * Test 4: Test SMTP Connection
 */
async function testSMTPConnection() {
  log.header('🔍 TEST 4: SMTP Connection Test');

  if (!process.env.SMTP_HOST || !process.env.SMTP_PORT) {
    log.error('SMTP configuration missing');
    return false;
  }

  try {
    const transporter = nodemailer.createTransport({
      host: process.env.SMTP_HOST,
      port: parseInt(process.env.SMTP_PORT),
      secure: process.env.SMTP_PORT === '465',
      auth: {
        user: process.env.SMTP_USER,
        pass: process.env.SMTP_PASSWORD,
      },
      connectionTimeout: 5000,
      socketTimeout: 5000,
    });

    const verified = await transporter.verify();
    if (verified) {
      log.success(`SMTP server connected: ${process.env.SMTP_HOST}:${process.env.SMTP_PORT}`);
      return true;
    } else {
      log.error('SMTP connection failed');
      return false;
    }
  } catch (error) {
    log.error(`SMTP connection error: ${error.message}`);
    return false;
  }
}

/**
 * Test 5: Test Gmail Connection
 */
async function testGmailConnection() {
  log.header('🔍 TEST 5: Gmail SMTP Connection Test');

  if (!process.env.ADMIN_BOOKING_EMAIL || !process.env.ADMIN_BOOKING_EMAIL_PASSWORD) {
    log.error('Gmail configuration missing');
    return false;
  }

  if (!process.env.ADMIN_BOOKING_EMAIL.includes('gmail.com')) {
    log.info('Admin email is not Gmail, skipping Gmail test');
    return true;
  }

  try {
    const transporter = nodemailer.createTransport({
      service: 'gmail',
      auth: {
        user: process.env.ADMIN_BOOKING_EMAIL,
        pass: process.env.ADMIN_BOOKING_EMAIL_PASSWORD,
      },
      connectionTimeout: 5000,
      socketTimeout: 5000,
    });

    const verified = await transporter.verify();
    if (verified) {
      log.success(`Gmail SMTP connected: ${process.env.ADMIN_BOOKING_EMAIL}`);
      return true;
    } else {
      log.error('Gmail connection failed - check App Password');
      log.info('Generate App Password: https://myaccount.google.com/apppasswords');
      return false;
    }
  } catch (error) {
    log.error(`Gmail connection error: ${error.message}`);
    if (error.message.includes('Invalid login')) {
      log.warning('Hint: Gmail requires App Password, not regular password');
      log.info('Generate at: https://myaccount.google.com/apppasswords');
    }
    return false;
  }
}

/**
 * Test 6: Verify Email Service Module
 */
async function testEmailServiceModule() {
  log.header('🔍 TEST 6: Email Service Module Test');

  try {
    const emailService = require('./email-service');
    
    const requiredFunctions = [
      'createEmailTransporter',
      'sendOTPEmail',
      'sendBookingConfirmationEmail',
      'sendAdminBookingNotification',
      'getEmailTransporter',
    ];

    let allPresent = true;
    for (const funcName of requiredFunctions) {
      if (typeof emailService[funcName] === 'function') {
        log.success(`${funcName}() available`);
      } else {
        log.error(`${funcName}() NOT FOUND`);
        allPresent = false;
      }
    }

    return allPresent;
  } catch (error) {
    log.error(`Email service module error: ${error.message}`);
    return false;
  }
}

/**
 * Test 7: Check .env Protection
 */
async function testFileProtection() {
  log.header('🔍 TEST 7: File Protection Check');

  const fs = require('fs');
  const path = require('path');

  try {
    // Check if .gitignore exists and contains .env
    const gitignorePath = path.join(__dirname, '.gitignore');
    if (fs.existsSync(gitignorePath)) {
      const gitignoreContent = fs.readFileSync(gitignorePath, 'utf8');
      if (gitignoreContent.includes('.env')) {
        log.success('.env is in .gitignore');
      } else {
        log.warning('.env NOT in .gitignore - add it!');
      }
    } else {
      log.warning('.gitignore file not found');
    }

    // Check if .env.example exists
    const envExamplePath = path.join(__dirname, '.env.example');
    if (fs.existsSync(envExamplePath)) {
      log.success('.env.example file found');
    } else {
      log.warning('.env.example file NOT found');
    }

    // Get file stats
    const envPath = path.join(__dirname, '.env');
    if (fs.existsSync(envPath)) {
      const stats = fs.statSync(envPath);
      const permissions = (stats.mode & parseInt('777', 8)).toString(8);
      log.success(`.env exists with permissions: ${permissions}`);
      
      if (permissions === '600') {
        log.success('File permissions are secure (600)');
      } else {
        log.warning(`File permissions are ${permissions}, recommended: 600`);
      }
    }

    return true;
  } catch (error) {
    log.error(`File protection check error: ${error.message}`);
    return false;
  }
}

/**
 * Generate Summary Report
 */
async function generateReport() {
  log.header('📊 EMAIL CONFIGURATION VERIFICATION REPORT');

  const results = {
    'SMTP Configuration': await testSMTPConfig(),
    'Booking Email Config': await testBookingEmailConfig(),
    'Admin Email Config': await testAdminEmailConfig(),
    'SMTP Connection': await testSMTPConnection(),
    'Gmail Connection': await testGmailConnection(),
    'Email Service Module': await testEmailServiceModule(),
    'File Protection': await testFileProtection(),
  };

  log.divider();
  log.header('📋 RESULTS SUMMARY');

  let passed = 0;
  let failed = 0;

  for (const [test, result] of Object.entries(results)) {
    if (result) {
      log.success(`${test}`);
      passed++;
    } else {
      log.error(`${test}`);
      failed++;
    }
  }

  log.divider();
  log.header(`🎯 FINAL RESULT: ${passed}/${Object.keys(results).length} TESTS PASSED`);

  if (failed === 0) {
    log.success('✅ All email configurations are correct!');
    log.success('✅ Ready for production deployment');
    return 0;
  } else {
    log.error(`❌ ${failed} test(s) failed - review above for details`);
    return 1;
  }
}

/**
 * Main execution
 */
(async () => {
  try {
    const exitCode = await generateReport();
    process.exit(exitCode);
  } catch (error) {
    log.error(`Verification error: ${error.message}`);
    console.error(error);
    process.exit(1);
  }
})();
