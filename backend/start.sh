#!/bin/bash
# ── Render Start Script ──────────────────────────────────────────
# Runs on every deploy of the EuroAqua backend on Render.com.
# 1. Generates Prisma client
# 2. Applies all pending migrations
# 3. Seeds the database with admin + spare parts
# 4. Starts the Node.js API server

set -e

echo "========================================"
echo "  EuroAqua Backend - Render Deploy"
echo "========================================"

echo ""
echo "[1/4] Generating Prisma Client..."
npx prisma generate

echo ""
echo "[2/4] Applying database migrations..."
npx prisma migrate deploy

echo ""
echo "[3/4] Seeding database (idempotent)..."
node prisma/seed.js || echo "⚠️  Seed step skipped (may already be seeded)"

echo ""
echo "[4/4] Starting API server..."
echo "========================================"
exec npm start
