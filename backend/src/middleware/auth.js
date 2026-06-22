const jwt = require('jsonwebtoken');

/**
 * Middleware: verify a customer JWT from Authorization header.
 * Sets req.user = { id, phone, name, points, ... }
 */
function customerAuth(req, res, next) {
  const header = req.headers.authorization;
  if (!header || !header.startsWith('Bearer ')) {
    return res.status(401).json({ error: 'Missing or invalid token' });
  }
  try {
    const decoded = jwt.verify(header.split(' ')[1], process.env.JWT_CUSTOMER_SECRET);
    req.user = decoded; // { id, phone, name, points, ... }
    next();
  } catch {
    return res.status(401).json({ error: 'Invalid or expired token' });
  }
}

/**
 * Middleware: verify an admin JWT.
 */
function adminAuth(req, res, next) {
  const header = req.headers.authorization;
  if (!header || !header.startsWith('Bearer ')) {
    return res.status(401).json({ error: 'Missing or invalid admin token' });
  }
  try {
    const decoded = jwt.verify(header.split(' ')[1], process.env.JWT_ADMIN_SECRET);
    req.admin = decoded; // { id, email, name }
    next();
  } catch {
    return res.status(401).json({ error: 'Invalid or expired admin token' });
  }
}

module.exports = { customerAuth, adminAuth };
