const { PrismaClient } = require('@prisma/client');
const bcrypt = require('bcryptjs');
const crypto = require('crypto');
const dotenv = require('dotenv');

dotenv.config({ path: require('path').join(__dirname, '..', '.env') });

const prisma = new PrismaClient();

async function main() {
  console.log('🌱 Seeding EuroAqua database...\n');

  // ── Default admin ─────────────────────────────────────────
  const adminEmail = process.env.ADMIN_EMAIL || 'admin@euroaqua.com';
  const adminPass = process.env.ADMIN_PASSWORD || 'admin123';
  const hash = await bcrypt.hash(adminPass, 12);

  const admin = await prisma.admin.upsert({
    where: { email: adminEmail },
    update: {},
    create: { email: adminEmail, passwordHash: hash, name: 'EuroAqua Admin' },
  });
  console.log(`✅ Admin: ${admin.email} (password: ${adminPass})`);

  // ── Spare Parts Rewards (water filter replacement parts) ──
  // These are what customers can redeem their points for.
  const spareParts = [
    { icon: '💧', name: 'Carbon Filter Cartridge', description: '10-inch activated carbon block filter cartridge for RO systems', pointsCost: 400, category: 'Filters', popular: true },
    { icon: '🫧', name: 'Sediment Filter 10"', description: '5-micron spun sediment filter cartridge', pointsCost: 300, category: 'Filters', popular: true },
    { icon: '💧', name: 'Post Carbon Filter', description: 'Inline post-carbon filter with silver impregnation', pointsCost: 350, category: 'Filters', popular: false },
    { icon: '🔬', name: 'RO Membrane 100GPD', description: '100 gallons per day reverse osmosis membrane', pointsCost: 1500, category: 'Filters', popular: true },
    { icon: '🔬', name: 'RO Membrane 75GPD', description: '75 gallons per day reverse osmosis membrane', pointsCost: 1200, category: 'Filters', popular: false },
    { icon: '🔮', name: 'UV Lamp Assembly', description: 'UV sterilization lamp with housing for water purification', pointsCost: 800, category: 'Accessories', popular: true },
    { icon: '🔧', name: 'Flow Control Valve', description: 'Flow restrictor valve for RO system waste water control', pointsCost: 250, category: 'Accessories', popular: false },
    { icon: '💧', name: 'Alkaline Cartridge', description: 'Alkaline mineral filter cartridge for pH enhancement', pointsCost: 600, category: 'Filters', popular: false },
    { icon: '🔧', name: 'Float Valve Assembly', description: 'Auto shut-off float valve for storage tank', pointsCost: 350, category: 'Accessories', popular: false },
    { icon: '🔧', name: 'Pressure Gauge', description: 'RO system pressure gauge for monitoring', pointsCost: 200, category: 'Accessories', popular: false },
    { icon: '🔧', name: 'Adapter Kit (Tap)', description: 'Wall-mount tap adapter kit for installation', pointsCost: 300, category: 'Accessories', popular: false },
    { icon: '🔧', name: 'Pre-Filter Housing', description: '10-inch transparent pre-filter housing with bracket', pointsCost: 500, category: 'Accessories', popular: false },
    { icon: '🔩', name: 'Membrane Housing', description: 'Standard 1812 membrane housing for RO systems', pointsCost: 450, category: 'Accessories', popular: false },
    { icon: '🔧', name: 'Storage Tank Valve', description: 'Shut-off valve for RO storage tank', pointsCost: 200, category: 'Accessories', popular: false },
    { icon: '🔧', name: 'Drain Saddle Valve', description: '1/4 inch drain saddle valve for waste water', pointsCost: 150, category: 'Accessories', popular: false },
    { icon: '🔧', name: 'Pipe Connector Set', description: 'Complete set of push-fit connectors for RO installation', pointsCost: 250, category: 'Accessories', popular: false },
    { icon: '🔧', name: 'Mineral Cartridge', description: 'Natural mineral cartridge for health water benefits', pointsCost: 550, category: 'Filters', popular: false },
    { icon: '🔧', name: 'TDS Controller', description: 'Manual TDS adjustment controller for RO system', pointsCost: 400, category: 'Accessories', popular: false },
    { icon: '🔧', name: 'Pump Assembly', description: 'Booster pump 100GPD for low water pressure areas', pointsCost: 1000, category: 'Accessories', popular: false },
    { icon: '🔧', name: 'SMPS Power Adapter', description: '24V DC SMPS power adapter for RO pump and solenoid', pointsCost: 350, category: 'Accessories', popular: false },
  ];

  const existingRewards = await prisma.reward.count();
  if (existingRewards === 0) {
    for (const part of spareParts) {
      const id = `${part.category}-${part.name}`.replace(/\s+/g, '-').toLowerCase();
      const created = await prisma.reward.create({
        data: {
          id,
          icon: part.icon,
          name: part.name,
          description: part.description,
          pointsCost: part.pointsCost,
          category: part.category,
          popular: part.popular,
          active: true,
        },
      });
      console.log(`✅ Reward: ${created.icon} ${created.name} → ${created.pointsCost} pts`);
    }
  } else {
    console.log(`⏭️  Rewards already exist (${existingRewards}), skipping reward seeding`);
  }

  // ── Standalone QR codes ─────────────────────────────────────
  const sampleQrs = [
    { label: 'RO-Solution Grand Star', pointsValue: 100 },
    { label: 'RO-Solution Prime Star', pointsValue: 50 },
    { label: 'Always Aqua 12L', pointsValue: 20 },
    { label: 'Aqua Fresh Mineral Pot', pointsValue: 30 },
    { label: 'Euro Aqua Service Voucher', pointsValue: 75 },
  ];

  const existingQrCount = await prisma.qrCode.count();
  if (existingQrCount === 0) {
    for (const q of sampleQrs) {
      const token = `EA-${q.label.toLowerCase().replace(/[^a-z0-9]+/g, '-').replace(/^-|-$/g, '')}-${crypto.randomBytes(4).toString('hex').toUpperCase()}`;
      const created = await prisma.qrCode.create({
        data: { token, label: q.label, pointsValue: q.pointsValue, status: 'active' },
      });
      console.log(`✅ QR Code: ${created.label} → ${created.token} (${created.pointsValue} pts)`);
    }
  } else {
    console.log(`⏭️  QR codes already exist (${existingQrCount}), skipping QR seeding`);
  }

  console.log('\n🎉 Seed complete!');
  console.log('\n📋 Admin login:');
  console.log(`   Email:    ${adminEmail}`);
  console.log(`   Password: ${adminPass}`);
}

main()
  .catch((e) => { console.error(e); process.exit(1); })
  .finally(() => prisma.$disconnect());
