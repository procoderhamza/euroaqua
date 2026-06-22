const express = require('express');
const jwt = require('jsonwebtoken');
const bcrypt = require('bcryptjs');
const prisma = require('../db');
const { sendOtp } = require('../services/otp');
const { customerAuth, adminAuth } = require('../middleware/auth');

const router = express.Router();

// ── Helpers ─────────────────────────────────────────────────────
function generateCode() {
  return Math.floor(100000 + Math.random() * 900000).toString();
}

function generateToken(payload, secret) {
  return jwt.sign(payload, secret, { expiresIn: process.env.JWT_EXPIRES_IN || '7d' });
}

// ── Customer: Request OTP ──────────────────────────────────────
router.post('/otp/request', async (req, res) => {
  try {
    const { phone } = req.body;
    if (!phone || !/^\d{10}$/.test(phone)) {
      return res.status(400).json({ error: 'Valid 10-digit phone number required' });
    }

    const code = generateCode();
    const expiresAt = new Date(Date.now() + 5 * 60 * 1000); // 5 min

    // Delete any recent unused OTP for this phone
    await prisma.otpCode.deleteMany({
      where: { phone, consumed: false, expiresAt: { gt: new Date() } },
    });

    // Create OTP record
    await prisma.otpCode.create({
      data: { phone, code, expiresAt },
    });

    // Send via MSG91 (or log in dev mode)
    await sendOtp(phone, code);

    res.json({ message: 'OTP sent', phone });
  } catch (err) {
    console.error('OTP request error:', err);
    res.status(500).json({ error: 'Failed to send OTP' });
  }
});

// ── Customer: Verify OTP → Login/Signup ────────────────────────
router.post('/otp/verify', async (req, res) => {
  try {
    const { phone, code } = req.body;
    if (!phone || !code) {
      return res.status(400).json({ error: 'Phone and code required' });
    }

    // Find valid OTP
    const otp = await prisma.otpCode.findFirst({
      where: {
        phone,
        code,
        consumed: false,
        expiresAt: { gt: new Date() },
      },
    });

    if (!otp) {
      return res.status(401).json({ error: 'Invalid or expired OTP' });
    }

    // Mark consumed
    await prisma.otpCode.update({ where: { id: otp.id }, data: { consumed: true } });

    // Find or create user
    let user = await prisma.user.findUnique({ where: { phone } });
    if (!user) {
      user = await prisma.user.create({ data: { phone } });
    }

    if (user.blocked) {
      return res.status(403).json({ error: 'Account blocked. Contact support.' });
    }

    // Generate JWT with fresh user data
    user = await prisma.user.findUnique({ where: { phone } });
    const token = generateToken(
      { id: user.id, phone: user.phone, name: user.name, points: user.points },
      process.env.JWT_CUSTOMER_SECRET
    );

    res.json({
      token,
      user: {
        id: user.id,
        phone: user.phone,
        name: user.name,
        points: user.points,
        totalScans: user.totalScans,
        isNewUser: user.createdAt.getTime() > Date.now() - 10000, // just created
      },
    });
  } catch (err) {
    console.error('OTP verify error:', err);
    res.status(500).json({ error: 'Verification failed' });
  }
});

// ── Admin: Login (email + password) ────────────────────────────
router.post('/admin/login', async (req, res) => {
  try {
    const { email, password } = req.body;
    if (!email || !password) {
      return res.status(400).json({ error: 'Email and password required' });
    }

    const admin = await prisma.admin.findUnique({ where: { email } });
    if (!admin) {
      return res.status(401).json({ error: 'Invalid credentials' });
    }

    const valid = await bcrypt.compare(password, admin.passwordHash);
    if (!valid) {
      return res.status(401).json({ error: 'Invalid credentials' });
    }

    const token = generateToken(
      { id: admin.id, email: admin.email, name: admin.name },
      process.env.JWT_ADMIN_SECRET
    );

    res.json({ token, admin: { id: admin.id, email: admin.email, name: admin.name } });
  } catch (err) {
    console.error('Admin login error:', err);
    res.status(500).json({ error: 'Login failed' });
  }
});

module.exports = router;
