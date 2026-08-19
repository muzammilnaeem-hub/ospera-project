#!/usr/bin/env node

/**
 * OSPERA Backend - Test Script
 * Run: node test-backend.js
 */

const http = require('http');

const BASE_URL = 'http://localhost:5000';

// Colors for console
const colors = {
  reset: '\x1b[0m',
  green: '\x1b[32m',
  red: '\x1b[31m',
  yellow: '\x1b[33m',
  blue: '\x1b[34m',
};

function log(color, message) {
  console.log(`${colors[color]}${message}${colors.reset}`);
}

async function makeRequest(method, path, body = null) {
  return new Promise((resolve, reject) => {
    const url = new URL(path, BASE_URL);
    const options = {
      hostname: url.hostname,
      port: url.port,
      path: url.pathname + url.search,
      method: method,
      headers: {
        'Content-Type': 'application/json',
      },
    };

    const req = http.request(options, (res) => {
      let data = '';
      res.on('data', (chunk) => {
        data += chunk;
      });
      res.on('end', () => {
        try {
          resolve({
            status: res.statusCode,
            body: JSON.parse(data),
            headers: res.headers,
          });
        } catch {
          resolve({
            status: res.statusCode,
            body: data,
            headers: res.headers,
          });
        }
      });
    });

    req.on('error', reject);

    if (body) {
      req.write(JSON.stringify(body));
    }
    req.end();
  });
}

async function runTests() {
  log('blue', '\n╔════════════════════════════════════════╗');
  log('blue', '║   OSPERA Backend Test Suite           ║');
  log('blue', '╚════════════════════════════════════════╝\n');

  let testsPassed = 0;
  let testsFailed = 0;

  // Test 1: Health Check
  log('yellow', '1️⃣  Testing Health Endpoint...');
  try {
    const health = await makeRequest('GET', '/api/health');
    if (health.status === 200) {
      log('green', '   ✅ Health check passed');
      testsPassed++;
    } else {
      log('red', '   ❌ Health check failed');
      testsFailed++;
    }
  } catch (err) {
    log('red', `   ❌ Error: ${err.message}`);
    testsFailed++;
  }

  // Test 2: Signup
  log('yellow', '\n2️⃣  Testing Signup...');
  const testEmail = `test-${Date.now()}@ospera.com`;
  try {
    const signup = await makeRequest('POST', '/api/auth/signup', {
      role: 'supplier',
      email: testEmail,
      password: 'Test123456',
      confirmPassword: 'Test123456',
      businessName: 'Test Company',
      authorizedPerson: 'Test User',
      phoneNumber: '03001234567',
    });

    if (signup.status === 201) {
      log('green', '   ✅ Signup successful');
      testsPassed++;
      global.testToken = signup.body.token;
      global.testUserId = signup.body.user.id;
      global.testEmail = testEmail;
    } else {
      log('red', `   ❌ Signup failed: ${signup.body.msg}`);
      testsFailed++;
    }
  } catch (err) {
    log('red', `   ❌ Error: ${err.message}`);
    testsFailed++;
  }

  // Test 3: Login
  log('yellow', '\n3️⃣  Testing Login...');
  try {
    const login = await makeRequest('POST', '/api/auth/login', {
      email: testEmail,
      password: 'Test123456',
    });

    if (login.status === 200 || login.status === 403) {
      log('green', '   ✅ Login endpoint working (status: ' + login.status + ')');
      testsPassed++;
    } else {
      log('red', `   ❌ Login failed`);
      testsFailed++;
    }
  } catch (err) {
    log('red', `   ❌ Error: ${err.message}`);
    testsFailed++;
  }

  // Test 4: Get Current User (with token)
  log('yellow', '\n4️⃣  Testing Get Current User...');
  if (global.testToken) {
    try {
      const options = {
        hostname: 'localhost',
        port: 5000,
        path: '/api/auth/me',
        method: 'GET',
        headers: {
          'Content-Type': 'application/json',
          'x-auth-token': global.testToken,
        },
      };

      const promise = new Promise((resolve, reject) => {
        const req = http.request(options, (res) => {
          let data = '';
          res.on('data', (chunk) => {
            data += chunk;
          });
          res.on('end', () => {
            try {
              resolve({
                status: res.statusCode,
                body: JSON.parse(data),
              });
            } catch {
              resolve({
                status: res.statusCode,
                body: data,
              });
            }
          });
        });
        req.on('error', reject);
        req.end();
      });

      const result = await promise;
      if (result.status === 200) {
        log('green', '   ✅ Get current user successful');
        testsPassed++;
      } else {
        log('red', `   ❌ Get current user failed (status: ${result.status})`);
        testsFailed++;
      }
    } catch (err) {
      log('red', `   ❌ Error: ${err.message}`);
      testsFailed++;
    }
  }

  // Summary
  log('blue', '\n╔════════════════════════════════════════╗');
  log('blue', `║   Tests Passed: ${testsPassed} / ${testsPassed + testsFailed}              ║`);
  log('blue', '╚════════════════════════════════════════╝\n');

  if (testsFailed === 0) {
    log('green', '✅ All tests passed!');
  } else {
    log('red', `❌ ${testsFailed} test(s) failed`);
  }

  process.exit(testsFailed === 0 ? 0 : 1);
}

// Check if server is running
log('yellow', 'Checking if server is running on port 5000...\n');

setTimeout(() => {
  makeRequest('GET', '/api/health')
    .then(() => {
      log('green', '✅ Server is running!\n');
      runTests();
    })
    .catch(() => {
      log('red', '❌ Server is not running on port 5000');
      log('yellow', '\nPlease start the server first:');
      log('yellow', '   npm run dev\n');
      process.exit(1);
    });
}, 1000);
