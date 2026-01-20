const mysql = require('mysql2/promise');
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

(async () => {
  try {
    const conn = await pool.getConnection();
    console.log('✅ MySQL Connection:    SUCCESS');
    
    // Check database
    const [db] = await conn.query('SELECT DATABASE()');
    console.log('✅ Database Name:       ' + db[0]['DATABASE()']);
    
    // Check tables
    const [tables] = await conn.query('SHOW TABLES');
    console.log('✅ Tables Count:        ' + tables.length);
    
    // Check users table
    const [users] = await conn.query('SELECT COUNT(*) as count FROM users');
    console.log('✅ Users in Database:   ' + users[0].count);
    
    // Check bookings table
    const [bookings] = await conn.query('SELECT COUNT(*) as count FROM bookings');
    console.log('✅ Bookings in DB:      ' + bookings[0].count);
    
    // Check critical tables
    const criticalTables = ['users', 'bookings', 'booking_items', 'addresses', 'scheduling', 'services'];
    console.log('');
    console.log('Critical Tables Status:');
    for (const table of criticalTables) {
      const [count] = await conn.query(`SELECT COUNT(*) as count FROM ${table}`);
      console.log('  ✅ ' + table + ': ' + count[0].count + ' records');
    }
    
    conn.release();
    console.log('');
    console.log('✅ All database checks passed!');
    process.exit(0);
  } catch (err) {
    console.log('❌ Connection Error:    ' + err.message);
    process.exit(1);
  }
})();
