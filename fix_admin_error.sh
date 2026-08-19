#!/bin/bash
# Quick fix script for Admin Pending Requests Error

echo "════════════════════════════════════════════════════════════"
echo "  OSPERA - Admin Pending Requests Error Fix"
echo "════════════════════════════════════════════════════════════"
echo ""

# Check if .env exists
if [ ! -f "frontend/.env" ]; then
    echo "ERROR: frontend/.env not found!"
    exit 1
fi

echo "Current .env content:"
cat frontend/.env
echo ""

echo "Updating .env for Web development..."
echo "Changing: http://10.0.2.2:5000 → http://localhost:5000"
echo ""

# Update .env
sed -i 's|API_BASE_URL=http://10.0.2.2:5000|API_BASE_URL=http://localhost:5000|' frontend/.env

echo "Updated .env:"
cat frontend/.env
echo ""

echo "Cleaning Flutter..."
cd frontend
flutter clean

echo "Getting dependencies..."
flutter pub get

echo ""
echo "════════════════════════════════════════════════════════════"
echo "  ✅ Fix Complete!"
echo ""
echo "  Next: Run the app"
echo "  $ flutter run -d chrome --web-port=5001"
echo ""
echo "  Then test:"
echo "  1. Login as admin"
echo "  2. Click 'Pending Requests'"
echo "  3. Should see suppliers without error ✅"
echo "════════════════════════════════════════════════════════════"
