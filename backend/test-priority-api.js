const http = require('http');

// Test the new priority tier endpoint
const testSetPriorityTier = () => {
  const postData = JSON.stringify({
    priorityTier: 1
  });

  const options = {
    hostname: 'localhost',
    port: 5000,
    path: '/api/admin/set-priority/507f1f77bcf86cd799439011', // Example MongoDB ObjectId
    method: 'PUT',
    headers: {
      'Content-Type': 'application/json',
      'Content-Length': Buffer.byteLength(postData),
      'x-auth-token': 'your-admin-token-here' // You'll need to replace this with a real admin token
    }
  };

  const req = http.request(options, (res) => {
    console.log(`Status: ${res.statusCode}`);
    console.log(`Headers:`, res.headers);

    res.setEncoding('utf8');
    let body = '';
    res.on('data', (chunk) => {
      body += chunk;
    });
    res.on('end', () => {
      console.log('Response body:', body);
    });
  });

  req.on('error', (e) => {
    console.error(`Problem with request: ${e.message}`);
  });

  req.write(postData);
  req.end();
};

// Run the test
testSetPriorityTier();