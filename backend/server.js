require('dotenv').config();
const express = require('express');
const http = require('http');
const { Server } = require('socket.io');
const connectDB = require('./config/db');
const cors = require('cors');

const app = express();
const server = http.createServer(app);
const io = new Server(server, {
  cors: { origin: '*', methods: ['GET', 'POST'] },
});

app.set('io', io);

// ✅ Connect to MongoDB Atlas
connectDB();

// ✅ Enable CORS (important for Flutter Web on Chrome) - ALLOW ALL ORIGINS FOR DEV
app.use(cors({
  origin: '*', // Allow all origins for development
  credentials: false,
  methods: ['GET', 'POST', 'PUT', 'DELETE', 'OPTIONS'],
  allowedHeaders: ['Content-Type', 'Authorization', 'x-auth-token'],
}));

// ✅ Parse incoming JSON
app.use(express.json());
app.use(express.urlencoded({ extended: true }));

// ✅ Health Check Endpoint
app.get('/api/health', (req, res) => {
  res.json({ status: 'OK', message: 'Server is running' });
});

// ✅ API routes
app.use('/api/auth', require('./routes/auth'));
app.use('/api/admin', require('./routes/admin'));
app.use('/api/supplier', require('./routes/supplier'));
app.use('/api/chat', require('./routes/chat'));
app.use('/api/messages', require('./routes/messages'));
app.use('/api/credit', require('./routes/credit'));
app.use('/api/investor', require('./routes/investor'));

// ✅ Product and Requirement routes
app.use('/api/products', require('./routes/productRoutes'));
app.use('/api/requirements', require('./routes/requirementRoutes'));
app.use('/api/rfqs', require('./routes/rfq'));

io.on('connection', (socket) => {
  socket.on('join_room', ({ role, userId }) => {
    if (role) socket.join(role);
    if (userId) socket.join(`user:${userId}`);
  });

  socket.on('disconnect', () => {
    // no-op
  });
});

// ✅ Error handling middleware
app.use((err, req, res, next) => {
  console.error(err.stack);
  res.status(500).json({ msg: 'Server error', error: err.message });
});

// ✅ Start server
const PORT = process.env.PORT || 5000;
server.listen(PORT, () => {
  console.log(`
╔════════════════════════════════════════╗
║   🚀 OSPERA Backend Server Running    ║
║   Port: ${PORT}                           ║
║   Environment: ${process.env.NODE_ENV || 'development'}        ║
╚════════════════════════════════════════╝
  `);
});
