const express = require('express');
const prisma = require('../db');
const { adminAuth } = require('../middleware/auth');
const { v4: uuidv4 } = require('uuid');

const router = express.Router();

// All admin routes require admin auth
router.use(adminAuth);

// ════════════════════════════════════════════════════════════════
//  DASHBOARD / ANALYTICS
// ════════════════════════════════════════════════════════════════

router.get('/dashboard', async (req, res) => {
  try {
    const [totalUsers, totalScans, totalRedemptions, totalPointsInCirculation] = await Promise.all([
      prisma.user.count(),
      prisma.scan.count(),
      prisma.redemption.count(),
      prisma.user.aggregate({ _sum: { points: true } }),
    ]);

    const today = new Date(); today.setHours(0, 0, 0, 0);
    const thisWeek = new Date(today); thisWeek.setDate(thisWeek.getDate() - 7);

    const [scansThisWeek, redemptionsThisWeek, newUsersThisWeek, pendingRedemptions] = await Promise.all([
      prisma.scan.count({ where: { createdAt: { gte: thisWeek } } }),
      prisma.redemption.count({ where: { createdAt: { gte: thisWeek } } }),
      prisma.user.count({ where: { createdAt: { gte: thisWeek } } }),
      prisma.redemption.count({ where: { status: 'pending' } }),
    ]);

    // Monthly scan data (last 6 months)
    const monthlyData = [];
    for (let i = 5; i >= 0; i--) {
      const d = new Date(today.getFullYear(), today.getMonth() - i, 1);
      const end = new Date(today.getFullYear(), today.getMonth() - i + 1, 0, 23, 59, 59);
      const scans = await prisma.scan.count({ where: { createdAt: { gte: d, lte: end } } });
      const redeems = await prisma.redemption.count({ where: { createdAt: { gte: d, lte: end } } });
      monthlyData.push({
        month: d.toLocaleString('default', { month: 'short' }),
        year: d.getFullYear(),
        scans,
        redemptions: redeems,
      });
    }

    // Recent transactions
    const recentScans = await prisma.scan.findMany({
      orderBy: { createdAt: 'desc' }, take: 10,
      include: { user: { select: { phone: true, name: true } }, qrCode: { include: { product: { select: { name: true } } } } },
    });
    const recentRedemptions = await prisma.redemption.findMany({
      orderBy: { createdAt: 'desc' }, take: 10,
      include: { user: { select: { phone: true, name: true } }, reward: { select: { name: true, icon: true } } },
    });

    res.json({
      stats: {
        totalUsers,
        totalScans,
        totalRedemptions,
        totalPointsInCirculation: totalPointsInCirculation._sum.points || 0,
        pendingRedemptions,
        scansThisWeek,
        redemptionsThisWeek,
        newUsersThisWeek,
      },
      monthlyData,
      recentTransactions: {
        scans: recentScans.map((s) => ({
          id: s.id, type: 'scan', user: s.user,
          productName: s.qrCode.label || (s.qrCode.product ? s.qrCode.product.name : 'Standalone QR'),
          points: s.points, createdAt: s.createdAt,
        })),
        redemptions: recentRedemptions.map((r) => ({
          id: r.id, type: 'redemption', user: r.user, reward: r.reward,
          pointsCost: r.pointsCost, code: r.code, status: r.status, createdAt: r.createdAt,
        })),
      },
    });
  } catch (err) {
    console.error('Dashboard error:', err);
    res.status(500).json({ error: 'Failed to fetch dashboard' });
  }
});

// ════════════════════════════════════════════════════════════════
//  REWARDS CRUD (spare parts catalog)
// ════════════════════════════════════════════════════════════════

router.get('/rewards', async (req, res) => {
  try {
    const rewards = await prisma.reward.findMany({ orderBy: { createdAt: 'asc' } });
    res.json(rewards);
  } catch (err) {
    console.error('Admin rewards list error:', err);
    res.status(500).json({ error: 'Failed' });
  }
});

router.post('/rewards', async (req, res) => {
  try {
    const { icon, name, description, pointsCost, category, popular } = req.body;
    if (!name || !pointsCost || !category) return res.status(400).json({ error: 'name, pointsCost, category required' });
    const id = `${category}-${name}`.replace(/\s+/g, '-').toLowerCase();
    const reward = await prisma.reward.create({
      data: { id, icon: icon || '🎁', name, description, pointsCost, category, popular: !!popular },
    });
    res.json(reward);
  } catch (err) {
    console.error('Create reward error:', err);
    res.status(500).json({ error: 'Failed to create reward' });
  }
});

router.put('/rewards/:id', async (req, res) => {
  try {
    const reward = await prisma.reward.update({
      where: { id: req.params.id },
      data: req.body,
    });
    res.json(reward);
  } catch (err) {
    console.error('Update reward error:', err);
    res.status(500).json({ error: 'Failed to update reward' });
  }
});

router.delete('/rewards/:id', async (req, res) => {
  try {
    await prisma.reward.delete({ where: { id: req.params.id } });
    res.json({ success: true });
  } catch (err) {
    console.error('Delete reward error:', err);
    res.status(500).json({ error: 'Failed to delete reward' });
  }
});

router.patch('/rewards/:id/toggle', async (req, res) => {
  try {
    const reward = await prisma.reward.findUnique({ where: { id: req.params.id } });
    const updated = await prisma.reward.update({
      where: { id: req.params.id },
      data: { active: !reward.active },
    });
    res.json(updated);
  } catch (err) {
    console.error('Toggle reward error:', err);
    res.status(500).json({ error: 'Failed' });
  }
});

// ════════════════════════════════════════════════════════════════
//  PRODUCTS CRUD (legacy — can be removed later)
// ════════════════════════════════════════════════════════════════

router.get('/products', async (req, res) => {
  try {
    const products = await prisma.product.findMany({
      orderBy: { createdAt: 'asc' },
      include: { _count: { select: { qrCodes: true } } },
    });
    res.json(products);
  } catch (err) {
    res.status(500).json({ error: 'Failed' });
  }
});

router.post('/products', async (req, res) => {
  try {
    const { name, description, pointsValue, category, modelCode } = req.body;
    if (!name || !pointsValue || !category || !modelCode) return res.status(400).json({ error: 'name, pointsValue, category, modelCode required' });
    const product = await prisma.product.create({ data: { name, description, pointsValue, category, modelCode } });
    res.json(product);
  } catch (err) {
    console.error('Create product error:', err);
    res.status(500).json({ error: 'Failed' });
  }
});

router.put('/products/:id', async (req, res) => {
  try {
    const product = await prisma.product.update({ where: { id: req.params.id }, data: req.body });
    res.json(product);
  } catch (err) {
    res.status(500).json({ error: 'Failed' });
  }
});

router.delete('/products/:id', async (req, res) => {
  try {
    await prisma.product.delete({ where: { id: req.params.id } });
    res.json({ success: true });
  } catch (err) {
    res.status(500).json({ error: 'Failed' });
  }
});

// ════════════════════════════════════════════════════════════════
//  QR CODE GENERATION
// ════════════════════════════════════════════════════════════════

// Generate QR codes for a product (batch)
router.post('/products/:productId/qr-generate', async (req, res) => {
  try {
    const { count = 10 } = req.body;
    const productId = req.params.productId;

    const product = await prisma.product.findUnique({ where: { id: productId } });
    if (!product) return res.status(404).json({ error: 'Product not found' });

    const qrCodes = [];
    for (let i = 0; i < Math.min(count, 500); i++) {
      const token = `EA-${product.modelCode}-${uuidv4().toString('hex').substring(0, 8).toUpperCase()}`;
      const qr = await prisma.qrCode.create({
        data: { token, productId, status: 'active' },
      });
      qrCodes.push(qr);
    }

    res.json({ generated: qrCodes.length, product: product.name, qrCodes });
  } catch (err) {
    console.error('QR generate error:', err);
    res.status(500).json({ error: 'Failed to generate QR codes' });
  }
});

// Download QR codes as PNG images
router.get('/products/:productId/qr-download', async (req, res) => {
  try {
    const productId = req.params.productId;
    const activeQrCodes = await prisma.qrCode.findMany({
      where: { productId, status: 'active' },
      orderBy: { createdAt: 'desc' },
      take: 200,
    });

    if (activeQrCodes.length === 0) {
      return res.status(404).json({ error: 'No active QR codes for this product' });
    }

    res.json({
      count: activeQrCodes.length,
      qrCodes: activeQrCodes.map((q) => ({ id: q.id, token: q.token, createdAt: q.createdAt })),
    });
  } catch (err) {
    res.status(500).json({ error: 'Failed' });
  }
});

// ════════════════════════════════════════════════════════════════
//  STANDALONE QR CODE GENERATION (not tied to a product)
// ════════════════════════════════════════════════════════════════

router.post('/qr-generate', async (req, res) => {
  try {
    const { label, pointsValue, count = 10 } = req.body;
    if (!label) return res.status(400).json({ error: 'label required' });
    if (!pointsValue || pointsValue < 1) return res.status(400).json({ error: 'pointsValue must be >= 1' });

    const safe = Math.min(parseInt(count) || 10, 500);
    const slug = label.toLowerCase().replace(/[^a-z0-9]+/g, '-').replace(/^-|-$/g, '').substring(0, 20);

    const qrCodes = [];
    for (let i = 0; i < safe; i++) {
      const token = `EA-${slug}-${uuidv4().toString('hex').substring(0, 8).toUpperCase()}`;
      const qr = await prisma.qrCode.create({
        data: { token, label, pointsValue, status: 'active' },
      });
      qrCodes.push(qr);
    }

    res.json({ generated: qrCodes.length, label, pointsValue, qrCodes });
  } catch (err) {
    console.error('Standalone QR generate error:', err);
    res.status(500).json({ error: 'Failed to generate QR codes' });
  }
});

// List all QR codes (optionally filtered by status), paginated
router.get('/qr-codes', async (req, res) => {
  try {
    const { status, page = 1, limit = 50 } = req.query;
    const where = {};
    if (status) where.status = status;
    const skip = (parseInt(page) - 1) * parseInt(limit);

    const [qrCodes, total] = await Promise.all([
      prisma.qrCode.findMany({
        where, skip, take: parseInt(limit),
        orderBy: { createdAt: 'desc' },
      }),
      prisma.qrCode.count({ where }),
    ]);

    res.json({ qrCodes, total, page: parseInt(page), limit: parseInt(limit) });
  } catch (err) {
    console.error('QR list error:', err);
    res.status(500).json({ error: 'Failed' });
  }
});

// ════════════════════════════════════════════════════════════════
//  USERS MANAGEMENT
// ════════════════════════════════════════════════════════════════

router.get('/users', async (req, res) => {
  try {
    const { search, page = 1, limit = 20 } = req.query;
    const where = {};
    if (search) {
      where.OR = [
        { phone: { contains: search } },
        { name: { contains: search } },
      ];
    }
    const skip = (parseInt(page) - 1) * parseInt(limit);

    const [users, total] = await Promise.all([
      prisma.user.findMany({
        where, skip, take: parseInt(limit),
        orderBy: { createdAt: 'desc' },
        select: { id: true, phone: true, name: true, points: true, totalScans: true, monthlyEarned: true, blocked: true, createdAt: true },
      }),
      prisma.user.count({ where }),
    ]);

    res.json({ users, total, page: parseInt(page), limit: parseInt(limit) });
  } catch (err) {
    res.status(500).json({ error: 'Failed' });
  }
});

router.get('/users/:id', async (req, res) => {
  try {
    const user = await prisma.user.findUnique({
      where: { id: req.params.id },
      include: { _count: { select: { scans: true, redemptions: true } } },
    });
    if (!user) return res.status(404).json({ error: 'User not found' });
    res.json(user);
  } catch (err) {
    res.status(500).json({ error: 'Failed' });
  }
});

// Block / unblock user
router.patch('/users/:id/block', async (req, res) => {
  try {
    const user = await prisma.user.findUnique({ where: { id: req.params.id } });
    const updated = await prisma.user.update({
      where: { id: req.params.id },
      data: { blocked: !user.blocked },
    });
    res.json({ blocked: updated.blocked });
  } catch (err) {
    res.status(500).json({ error: 'Failed' });
  }
});

// Adjust user points
router.post('/users/:id/points', async (req, res) => {
  try {
    const { amount, reason } = req.body;
    if (amount === undefined || !reason) return res.status(400).json({ error: 'amount and reason required' });

    const user = await prisma.user.findUnique({ where: { id: req.params.id } });
    if (!user) return res.status(404).json({ error: 'User not found' });

    const newPoints = user.points + amount;
    if (newPoints < 0) return res.status(400).json({ error: 'Points cannot go below zero' });

    await prisma.user.update({
      where: { id: req.params.id },
      data: { points: newPoints },
    });

    // Log the adjustment as a notification to the user
    await prisma.notification.create({
      data: {
        userId: req.params.id,
        title: amount > 0 ? 'Points Added' : 'Points Deducted',
        body: `${reason} — ${amount > 0 ? '+' : ''}${amount} points (Admin)`,
      },
    });

    res.json({ points: newPoints, change: amount, reason });
  } catch (err) {
    console.error('Points adjust error:', err);
    res.status(500).json({ error: 'Failed' });
  }
});

// ════════════════════════════════════════════════════════════════
//  TRANSACTIONS
// ════════════════════════════════════════════════════════════════

router.get('/transactions', async (req, res) => {
  try {
    const { type, userId, page = 1, limit = 50 } = req.query;
    const skip = (parseInt(page) - 1) * parseInt(limit);

    let scans = [];
    let redemptions = [];

    if (!type || type === 'scan') {
      scans = await prisma.scan.findMany({
        where: userId ? { userId } : {},
        orderBy: { createdAt: 'desc' },
        take: parseInt(limit), skip,
        include: {
          user: { select: { phone: true, name: true } },
          qrCode: { include: { product: { select: { name: true, modelCode: true } } } },
        },
      });
    }

    if (!type || type === 'redemption') {
      redemptions = await prisma.redemption.findMany({
        where: userId ? { userId } : {},
        orderBy: { createdAt: 'desc' },
        take: parseInt(limit), skip,
        include: {
          user: { select: { phone: true, name: true } },
          reward: { select: { name: true, icon: true } },
        },
      });
    }

    res.json({
      scans: scans.map((s) => ({
        ...s,
        userName: s.user.name,
        userPhone: s.user.phone,
        productName: s.qrCode.label || (s.qrCode.product ? s.qrCode.product.name : 'Standalone QR'),
      })),
      redemptions: redemptions.map((r) => ({
        ...r,
        userName: r.user.name,
        userPhone: r.user.phone,
        rewardName: r.reward.name,
      })),
    });
  } catch (err) {
    console.error('Transactions error:', err);
    res.status(500).json({ error: 'Failed' });
  }
});

// ════════════════════════════════════════════════════════════════
//  REDEMPTION MANAGEMENT (approve / reject / notify user)
// ════════════════════════════════════════════════════════════════

// List all redemptions (optionally filtered by status)
router.get('/redemptions', async (req, res) => {
  try {
    const { status, page = 1, limit = 50 } = req.query;
    const where = {};
    if (status) where.status = status;
    const skip = (parseInt(page) - 1) * parseInt(limit);

    const [redemptions, total] = await Promise.all([
      prisma.redemption.findMany({
        where, skip, take: parseInt(limit),
        orderBy: { createdAt: 'desc' },
        include: {
          user: { select: { phone: true, name: true } },
          reward: { select: { name: true, icon: true, category: true } },
        },
      }),
      prisma.redemption.count({ where }),
    ]);

    res.json({
      redemptions: redemptions.map((r) => ({
        ...r,
        userName: r.user.name,
        userPhone: r.user.phone,
        rewardName: r.reward.name,
        rewardIcon: r.reward.icon,
        rewardCategory: r.reward.category,
      })),
      total,
      page: parseInt(page),
      limit: parseInt(limit),
    });
  } catch (err) {
    console.error('Admin redemptions error:', err);
    res.status(500).json({ error: 'Failed' });
  }
});

// Update redemption status (approve, ready, picked_up, reject)
router.patch('/redemptions/:id/status', async (req, res) => {
  try {
    const { status, notes } = req.body;
    const validStatuses = ['pending', 'approved', 'ready', 'picked_up', 'rejected'];
    if (!validStatuses.includes(status)) {
      return res.status(400).json({ error: `Invalid status. Must be one of: ${validStatuses.join(', ')}` });
    }

    const existing = await prisma.redemption.findUnique({
      where: { id: req.params.id },
      include: { user: true, reward: true },
    });
    if (!existing) return res.status(404).json({ error: 'Redemption not found' });

    // If rejecting, refund points
    if (status === 'rejected' && existing.status !== 'rejected') {
      await prisma.user.update({
        where: { id: existing.userId },
        data: { points: { increment: existing.pointsCost } },
      });
    }

    const updated = await prisma.redemption.update({
      where: { id: req.params.id },
      data: { status, notes: notes || null },
    });

    // Notify the user about status change
    let notifTitle = '';
    let notifBody = '';

    switch (status) {
      case 'approved':
        notifTitle = 'Redemption Approved!';
        notifBody = `Your request for "${existing.reward.name}" has been approved. We are preparing it for collection.`;
        break;
      case 'ready':
        notifTitle = 'Spare Part Ready for Collection!';
        notifBody = `"${existing.reward.name}" is ready! Please visit the EuroAqua shop to collect it. Code: ${existing.code}`;
        break;
      case 'picked_up':
        notifTitle = 'Spare Part Collected';
        notifBody = `You have collected "${existing.reward.name}". Thank you for being a loyal EuroAqua customer!`;
        break;
      case 'rejected':
        notifTitle = 'Redemption Request Rejected';
        notifBody = `Your request for "${existing.reward.name}" was not approved. ${existing.pointsCost} points have been refunded to your account.${notes ? ' Reason: ' + notes : ''}`;
        break;
    }

    if (notifTitle) {
      await prisma.notification.create({
        data: {
          userId: existing.userId,
          title: notifTitle,
          body: notifBody,
        },
      });
    }

    res.json({
      ...updated,
      userName: existing.user.name,
      userPhone: existing.user.phone,
    });
  } catch (err) {
    console.error('Update redemption status error:', err);
    res.status(500).json({ error: 'Failed' });
  }
});

// ════════════════════════════════════════════════════════════════
//  NOTIFICATIONS
// ════════════════════════════════════════════════════════════════

// List all users (for targeting)
router.get('/notify/users-list', async (req, res) => {
  try {
    const users = await prisma.user.findMany({
      where: { blocked: false },
      select: { id: true, phone: true, name: true },
      orderBy: { createdAt: 'desc' },
    });
    res.json(users);
  } catch (err) {
    res.status(500).json({ error: 'Failed' });
  }
});

// Send notification (broadcast or to specific user)
router.post('/notify', async (req, res) => {
  try {
    const { title, body, userId } = req.body;
    if (!title || !body) return res.status(400).json({ error: 'title and body required' });

    if (userId) {
      await prisma.notification.create({ data: { userId, title, body } });
      res.json({ success: true, target: 'user', userId });
    } else {
      const users = await prisma.user.findMany({ select: { id: true } });
      const notifications = users.map((u) => ({ userId: u.id, title, body }));
      await prisma.notification.createMany({ data: notifications });
      res.json({ success: true, target: 'broadcast', count: users.length });
    }
  } catch (err) {
    console.error('Send notification error:', err);
    res.status(500).json({ error: 'Failed to send notification' });
  }
});

// Get admin notification history
router.get('/notify/history', async (req, res) => {
  try {
    const history = await prisma.notification.findMany({
      where: { userId: null },
      orderBy: { createdAt: 'desc' },
      take: 50,
    });
    res.json(history);
  } catch (err) {
    res.status(500).json({ error: 'Failed' });
  }
});

module.exports = router;
