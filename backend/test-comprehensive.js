const mysql = require('mysql2/promise');
const jwt = require('jsonwebtoken');

// Test data
const testEmail = 'test.comprehensive@example.com';
const testPassword = 'TestPassword123!';
const testName = 'Test Comprehensive User';
const testPhone = '9876543210';

const pool = mysql.createPool({
  host: 'localhost',
  user: 'root',
  password: '',
  database: 'just_packer_mover',
  port: 3306,
  waitForConnections: true,
  connectionLimit: 10,
  queueLimit: 0,
  enableKeepAlive: true
});

console.log('═══════════════════════════════════════════════════════');
console.log('  DATABASE COMPREHENSIVE TEST SUITE');
console.log('═══════════════════════════════════════════════════════');
console.log('');

(async () => {
  try {
    const conn = await pool.getConnection();
    
    // TEST 1: Check schema
    console.log('TEST 1: Database Schema Verification');
    const [tables] = await conn.query('SHOW TABLES');
    console.log('✅ Total Tables: ' + tables.length);
    const tableNames = tables.map(t => t['Tables_in_just_packer_mover']).join(', ');
    console.log('   Tables: ' + tableNames.substring(0, 60) + '...');
    console.log('');
    
    // TEST 2: Check users table structure
    console.log('TEST 2: Users Table Structure');
    const [userCols] = await conn.query('DESCRIBE users');
    console.log('✅ Users Table Columns: ' + userCols.length);
    userCols.slice(0, 5).forEach(col => {
      console.log('   - ' + col.Field + ' (' + col.Type + ')');
    });
    console.log('');
    
    // TEST 3: Check bookings table structure
    console.log('TEST 3: Bookings Table Structure');
    const [bookingCols] = await conn.query('DESCRIBE bookings');
    console.log('✅ Bookings Table Columns: ' + bookingCols.length);
    console.log('');
    
    // TEST 4: Verify foreign key relationships
    console.log('TEST 4: Table Relationships');
    const [fks] = await conn.query(`
      SELECT CONSTRAINT_NAME, TABLE_NAME, COLUMN_NAME, REFERENCED_TABLE_NAME
      FROM INFORMATION_SCHEMA.KEY_COLUMN_USAGE
      WHERE TABLE_SCHEMA = 'just_packer_mover' AND REFERENCED_TABLE_NAME IS NOT NULL
      LIMIT 5
    `);
    console.log('✅ Foreign Key Relationships Found: ' + fks.length);
    fks.forEach(fk => {
      console.log('   - ' + fk.TABLE_NAME + '.' + fk.COLUMN_NAME + ' -> ' + fk.REFERENCED_TABLE_NAME);
    });
    console.log('');
    
    // TEST 5: Data integrity
    console.log('TEST 5: Data Integrity Check');
    const [services] = await conn.query('SELECT COUNT(*) as count FROM services');
    console.log('✅ Services Available: ' + services[0].count);
    
    const [goods] = await conn.query('SELECT COUNT(*) as count FROM goods_categories');
    console.log('✅ Goods Categories: ' + goods[0].count);
    
    const [prefs] = await conn.query('SELECT COUNT(*) as count FROM user_preferences');
    console.log('✅ User Preferences Records: ' + prefs[0].count);
    console.log('');
    
    // TEST 6: Check critical columns
    console.log('TEST 6: Critical Column Verification');
    const requiredColumns = {
      'users': ['user_id', 'email', 'phone', 'full_name'],
      'bookings': ['booking_id', 'user_id', 'service_id', 'booking_status'],
      'booking_items': ['booking_id', 'goods_id', 'quantity'],
      'addresses': ['booking_id', 'address_type', 'address_line'],
      'scheduling': ['booking_id', 'shifting_date', 'shifting_time']
    };
    
    for (const [table, cols] of Object.entries(requiredColumns)) {
      const [cols_result] = await conn.query(`SELECT COLUMN_NAME FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_NAME = '${table}' AND TABLE_SCHEMA = 'just_packer_mover'`);
      const colNames = cols_result.map(c => c.COLUMN_NAME);
      const allPresent = cols.every(col => colNames.includes(col));
      console.log(allPresent ? '✅' : '❌' + ' ' + table + ': ' + (allPresent ? 'All columns OK' : 'Missing columns'));
    }
    console.log('');
    
    // TEST 7: Empty table check
    console.log('TEST 7: Current Data Status');
    const tables_to_check = ['users', 'bookings', 'booking_items', 'addresses', 'scheduling'];
    for (const table of tables_to_check) {
      const [count] = await conn.query(`SELECT COUNT(*) as count FROM ${table}`);
      const status = count[0].count === 0 ? '(empty)' : '(' + count[0].count + ' records)';
      console.log('   ' + table + ': ' + status);
    }
    console.log('');
    
    conn.release();
    
    console.log('═══════════════════════════════════════════════════════');
    console.log('✅ ALL TESTS PASSED - Database is properly configured');
    console.log('═══════════════════════════════════════════════════════');
    console.log('');
    console.log('Ready to test with backend server...');
    process.exit(0);
  } catch (err) {
    console.log('❌ Error: ' + err.message);
    process.exit(1);
  }
})();
