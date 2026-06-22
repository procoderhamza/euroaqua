const axios = require('axios');
const { v4: uuidv4 } = require('uuid');

const MSG91_BASE = 'https://api.msg91.com/api/v5';
const OTP_ROUTE = 4; // MSG91 default OTP route

/**
 * Send OTP via MSG91 (or log to console in dev mode).
 * Returns the generated code (for dev mode verification).
 */
async function sendOtp(phone, code) {
  const devMode = process.env.OTP_DEV_MODE === 'true';

  if (devMode) {
    console.log(`\n🔓 DEV OTP — Phone: ${phone}, Code: ${code}\n`);
    return { devMode: true, code };
  }

  const authKey = process.env.MSG91_AUTH_KEY;
  const templateId = process.env.MSG91_TEMPLATE_ID;
  const senderId = process.env.MSG91_SENDER_ID || 'EUROAQ';

  if (!authKey || !templateId) {
    throw new Error('MSG91_AUTH_KEY and MSG91_TEMPLATE_ID must be set when OTP_DEV_MODE is false');
  }

  // MSG91 OTP verify flow: send via OTP API, then verify later
  await axios.post(`${MSG91_BASE}/otp`, {
    template_id: templateId,
    mobile: `91${phone}`, // India prefix
    authkey: authKey,
    otp: code,
  }, {
    headers: { 'Content-Type': 'application/json' },
  });

  return { devMode: false };
}

module.exports = { sendOtp };
