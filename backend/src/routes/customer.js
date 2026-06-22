const express = require('express');
const prisma = require('../db');
const { customerAuth } = require('../middleware/auth');
const { v4: uuidv4 } = require('uuid');

const router = express.Router();

// All routes require customer auth
router.use(customerAuth);

// ── GET /customer/me ────────────────────────────────────────────
router.get('/me', async (req, res) => {
  try {
    const user = await prisma.user.findUnique({
      where: { id: req.user.id },
      select: {
        id: true, phone: true, name: true,
        points: true, totalScans: true, monthlyEarned: true,
        blocked: true, createdAt: true,
      },
    });
    if (!user) return res.status(404).json({ error: 'User not found' });
    res.json(user);
  } catch (err) {
    console.error('Get me error:', err);
    res.status(500).json({ error: 'Failed to fetch profile' });
  }
});

// ── PUT /customer/me — update name ────────────────────────────
router.put('/me', async (req, res) => {
  try {
    const { name } = req.body;
    const user = await prisma.user.update({
      where: { id: req.user.id },
      data: { name: name || undefined },
      select: { id: true, phone: true, name: true, points: true, totalScans: true },
    });
    res.json(user);
  } catch (err) {
    console.error('Update me error:', err);
    res.status(500).json({ error: 'Failed to update profile' });
  }
});

// ── GET /customer/rewards ───────────────────────────────────────
router.get('/rewards', async (req, res) => {
  try {
    const { category } = req.query;
    const where = { active: true };
    if (category && category !== 'All') {
      where.category = category;
    }
    const rewards = await prisma.reward.findMany({
      where,
      orderBy: [{ popular: 'desc' }, { pointsCost: 'asc' }],
    });
    res.json(rewards);
  } catch (err) {
    console.error('Get rewards error:', err);
    res.status(500).json({ error: 'Failed to fetch rewards' });
  }
});

// ── POST /customer/scan — validate QR and award points ─────────
router.post('/scan', async (req, res) => {
  try {
    const { token: qrToken } = req.body;
    if (!qrToken) {
      return res.status(400).json({ error: 'QR token required' });
    }

    // Find the QR code
    const qrCode = await prisma.qrCode.findUnique({
      where: { token: qrToken },
      include: { product: true },
    });

    if (!qrCode) {
      return res.status(404).json({ error: 'Invalid QR code. Not a genuine EuroAqua product.' });
    }

    if (qrCode.status === 'scanned') {
      return res.status(409).json({
        error: 'This QR code has already been scanned.',
        scannedAt: qrCode.scannedAt,
        scannedBy: qrCode.scannedByUserId,
      });
    }

    // Mark QR as scanned
    await prisma.qrCode.update({
      where: { id: qrCode.id },
      data: {
        status: 'scanned',
        scannedByUserId: req.user.id,
        scannedAt: new Date(),
      },
    });

    // Points come from linked product OR standalone pointsValue
    const points = qrCode.product ? qrCode.product.pointsValue : qrCode.pointsValue;
    const productName = qrCode.product ? qrCode.product.name : (qrCode.label || 'EuroAqua Product');
    const productDesc = qrCode.product ? qrCode.product.description : null;
    const modelCode = qrCode.product ? qrCode.product.modelCode : null;
    const category = qrCode.product ? qrCode.product.category : null;

    // Update user stats
    const now = new Date();
    const monthStart = new Date(now.getFullYear(), now.getMonth(), 1);
    const scansThisMonth = await prisma.scan.count({
      where: { userId: req.user.id, createdAt: { gte: monthStart } },
    });

    await prisma.user.update({
      where: { id: req.user.id },
      data: {
        points: { increment: points },
        totalScans: { increment: 1 },
        monthlyEarned: scansThisMonth + points, // recalc
      },
    });

    // Create scan record
    const scan = await prisma.scan.create({
      data: {
        userId: req.user.id,
        qrCodeId: qrCode.id,
        productId: qrCode.productId || 'standalone',
        points,
      },
      include: { qrCode: { include: { product: true } } },
    });

    // Refresh user data
    const user = await prisma.user.findUnique({ where: { id: req.user.id } });

    res.json({
      success: true,
      points,
      productName,
      productDescription: productDesc,
      modelCode: modelCode,
      warranty: category === 'Purifiers' ? '1 Year Warranty Activated' : null,
      user: {
        points: user.points,
        totalScans: user.totalScans,
        monthlyEarned: user.monthlyEarned,
      },
      scan: { id: scan.id, createdAt: scan.createdAt },
    });
  } catch (err) {
    console.error('Scan error:', err);
    res.status(500).json({ error: 'Scan failed' });
  }
});

// ── POST /customer/redeem — request a spare part redemption ─────
router.post('/redeem', async (req, res) => {
  try {
    const { rewardId } = req.body;
    if (!rewardId) return res.status(400).json({ error: 'Reward ID required' });

    const reward = await prisma.reward.findUnique({ where: { id: rewardId } });
    if (!reward || !reward.active) {
      return res.status(404).json({ error: 'Reward not found or unavailable' });
    }

    const user = await prisma.user.findUnique({ where: { id: req.user.id } });
    if (user.points < reward.pointsCost) {
      return res.status(400).json({ error: 'Insufficient points', required: reward.pointsCost, available: user.points });
    }

    // Generate redeem code
    const code = `EA-${uuidv4().toString('hex').substring(0, 8).toUpperCase()}`;

    // Deduct points and create redemption (status = pending, awaiting admin approval)
    await prisma.$transaction([
      prisma.user.update({
        where: { id: req.user.id },
        data: { points: { decrement: reward.pointsCost } },
      }),
      prisma.redemption.create({
        data: {
          userId: req.user.id,
          rewardId,
          pointsCost: reward.pointsCost,
          code,
          status: 'pending',
        },
      }),
    ]);

    // Notify admin about new redemption request
    await prisma.notification.create({
      data: {
        userId: null, // broadcast — admin will see it
        title: 'New Redemption Request',
        body: `${user.name || user.phone} requested "${reward.name}" (${reward.pointsCost} pts). Code: ${code}`,
      },
    });

    // Notify user that their request is submitted
    await prisma.notification.create({
      data: {
        userId: req.user.id,
        title: 'Redemption Request Submitted',
        body: `Your request for "${reward.name}" (${reward.pointsCost} points) has been submitted. The admin will review it shortly. Collect from the EuroAqua shop once approved.`,
      },
    });

    const updatedUser = await prisma.user.findUnique({ where: { id: req.user.id } });

    res.json({
      success: true,
      code,
      pointsDeducted: reward.pointsCost,
      remainingPoints: updatedUser.points,
      reward: { name: reward.name, icon: reward.icon },
      message: 'Your spare part request has been submitted. You will be notified when it is ready for collection at the EuroAqua shop.',
    });
  } catch (err) {
    console.error('Redeem error:', err);
    res.status(500).json({ error: 'Redemption failed' });
  }
});

// ── GET /customer/activity ──────────────────────────────────────
router.get('/activity', async (req, res) => {
  try {
    const { page = 1, limit = 20 } = req.query;
    const skip = (parseInt(page) - 1) * parseInt(limit);

    const scans = await prisma.scan.findMany({
      where: { userId: req.user.id },
      include: { qrCode: { include: { product: true } } },
      orderBy: { createdAt: 'desc' },
      take: parseInt(limit),
      skip,
    });

    const redemptions = await prisma.redemption.findMany({
      where: { userId: req.user.id },
      include: { reward: true },
      orderBy: { createdAt: 'desc' },
      take: parseInt(limit),
      skip,
    });

    // Merge and sort by time
    const activity = [
      ...scans.map((s) => ({
        id: s.id,
        type: 'scan',
        title: s.qrCode.label || (s.qrCode.product ? s.qrCode.product.name : 'EuroAqua Reward'),
        subtitle: `+${s.points} points earned`,
        points: s.points,
        createdAt: s.createdAt,
      })),
      ...redemptions.map((r) => ({
        id: r.id,
        type: 'redemption',
        title: r.reward.name,
        subtitle: `-${r.pointsCost} points • ${r.status}`,
        points: -r.pointsCost,
        createdAt: r.createdAt,
      })),
    ].sort((a, b) => b.createdAt - a.createdAt);

    res.json(activity);
  } catch (err) {
    console.error('Activity error:', err);
    res.status(500).json({ error: 'Failed to fetch activity' });
  }
});

// ── GET /customer/notifications ─────────────────────────────────
router.get('/notifications', async (req, res) => {
  try {
    const notifications = await prisma.notification.findMany({
      where: {
        OR: [{ userId: req.user.id }, { userId: null }],
      },
      orderBy: { createdAt: 'desc' },
      take: 50,
    });
    res.json(notifications);
  } catch (err) {
    console.error('Notifications error:', err);
    res.status(500).json({ error: 'Failed to fetch notifications' });
  }
});

// ── PUT /customer/notifications/:id/read ────────────────────────
router.put('/notifications/:id/read', async (req, res) => {
  try {
    await prisma.notification.update({
      where: { id: req.params.id, userId: req.user.id },
      data: { readAt: new Date() },
    });
    res.json({ success: true });
  } catch (err) {
    console.error('Mark read error:', err);
    res.status(500).json({ error: 'Failed to mark notification' });
  }
});

// ── POST /customer/device-token — register FCM token ───────────
router.post('/device-token', async (req, res) => {
  try {
    const { token } = req.body;
    if (!token) return res.status(400).json({ error: 'Token required' });

    await prisma.deviceToken.upsert({
      where: { id: `dt-${req.user.id}` },
      update: { token },
      create: { id: `dt-${req.user.id}`, userId: req.user.id, token },
    });

    res.json({ success: true });
  } catch (err) {
    console.error('Device token error:', err);
    res.status(500).json({ error: 'Failed to register device' });
  }
});

module.exports = router;
