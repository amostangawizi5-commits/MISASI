#!/bin/bash
# seed_test_data.sh — Inaunda wanachama 6 wenye roles tofauti

set -e

API="http://localhost:4000/api/v1"
PSQL="psql -U misasi_user -d misasi_db -h localhost -t -A -c"

echo "🌱 Seeding test data..."

declare -A USERS=(
  ["+255700000001"]="Amos Mwenyekiti|password123|CHAIR"
  ["+255700000002"]="Neema Katibu|password123|SECRETARY"
  ["+255700000003"]="Juma Mhasibu|password123|ACCOUNTANT"
  ["+255700000004"]="Rehema Nidhamu|password123|DISCIPLINE_HEAD"
  ["+255700000005"]="Baraka Mwanachama|password123|MEMBER"
  ["+255700000006"]="Zawadi Mwanachama|password123|MEMBER"
)

for PHONE in "${!USERS[@]}"; do
  IFS='|' read -r NAME PASS ROLE <<< "${USERS[$PHONE]}"

  # Check if user exists
  EXISTS=$($PSQL "SELECT COUNT(*) FROM users WHERE phone='$PHONE';")
  if [ "$EXISTS" -gt "0" ]; then
    echo "⏭️  $PHONE already exists"
    continue
  fi

  # Register
  RESP=$(curl -s -X POST $API/auth/register \
    -H "Content-Type: application/json" \
    -d "{\"fullName\":\"$NAME\",\"phone\":\"$PHONE\",\"password\":\"$PASS\"}")

  OTP=$(echo "$RESP" | grep -o '"devOtp":"[^"]*"' | cut -d'"' -f4)

  if [ -z "$OTP" ]; then
    echo "❌ Register failed for $PHONE: $RESP"
    continue
  fi

  # Verify OTP
  curl -s -X POST $API/auth/verify-otp \
    -H "Content-Type: application/json" \
    -d "{\"phone\":\"$PHONE\",\"code\":\"$OTP\",\"purpose\":\"REGISTER\"}" > /dev/null

  # Assign role if not MEMBER
  if [ "$ROLE" != "MEMBER" ]; then
    $PSQL "
      INSERT INTO member_roles (user_id, role_id, is_active)
      SELECT u.id, r.id, TRUE
      FROM users u, roles r
      WHERE u.phone = '$PHONE' AND r.code = '$ROLE'
      ON CONFLICT DO NOTHING;
    " > /dev/null
    $PSQL "UPDATE members SET is_leader = TRUE WHERE user_id = (SELECT id FROM users WHERE phone = '$PHONE');" > /dev/null
  fi

  echo "✅ $PHONE → $NAME ($ROLE)"
done

echo ""
echo "🎉 Seed complete!"
echo ""
echo "📋 Summary:"
$PSQL "SELECT u.phone, m.full_name, string_agg(r.code, ', ') AS roles
       FROM users u
       JOIN members m ON m.user_id = u.id
       LEFT JOIN member_roles mr ON mr.user_id = u.id AND mr.is_active = TRUE
       LEFT JOIN roles r ON r.id = mr.role_id
       GROUP BY u.phone, m.full_name
       ORDER BY u.phone;"
