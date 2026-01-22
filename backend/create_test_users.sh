#!/bin/bash

# Create Test Users Script
# This adds sample users to your database for testing Discover

echo "🔧 Creating test users in database..."

# Connect to database and insert test users
psql -U postgres -d englishji << 'EOF'

-- Insert test user 1
INSERT INTO "User" (id, firebase_uid, name, username, bio, profile_image_url, language_level, interests, country, is_online, created_at, updated_at)
VALUES (
  gen_random_uuid(),
  'test_user_1',
  'Sarah Johnson',
  'sarah_j',
  'Language enthusiast from California 🌴',
  'https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=400&h=400&fit=crop',
  'Intermediate',
  ARRAY['Travel', 'Music', 'Cooking'],
  'USA',
  true,
  NOW(),
  NOW()
) ON CONFLICT (firebase_uid) DO NOTHING;

-- Insert test user 2
INSERT INTO "User" (id, firebase_uid, name, username, bio, profile_image_url, language_level, interests, country, is_online, created_at, updated_at)
VALUES (
  gen_random_uuid(),
  'test_user_2',
  'Takeshi Yamamoto',
  'takeshi_y',
  'Learning English for business 💼',
  'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=400&h=400&fit=crop',
  'Beginner',
  ARRAY['Business', 'Technology', 'Anime'],
  'Japan',
  true,
  NOW(),
  NOW()
) ON CONFLICT (firebase_uid) DO NOTHING;

-- Insert test user 3
INSERT INTO "User" (id, firebase_uid, name, username, bio, profile_image_url, language_level, interests, country, is_online, created_at, updated_at)
VALUES (
  gen_random_uuid(),
  'test_user_3',
  'Maria Garcia',
  'maria_g',
  'Spanish teacher helping others learn 📚',
  'https://images.unsplash.com/photo-1524504388940-b1c1722653e1?w=400&h=400&fit=crop',
  'Advanced',
  ARRAY['Teaching', 'Reading', 'Yoga'],
  'Spain',
  false,
  NOW(),
  NOW()
) ON CONFLICT (firebase_uid) DO NOTHING;

-- Verify insertion
SELECT username, is_online, country FROM "User";

EOF

echo "✅ Test users created!"
echo ""
echo "You should now see 3 users in Discover:"
echo "  - Sarah Johnson (USA, Online)"
echo "  - Takeshi Yamamoto (Japan, Online)"
echo "  - Maria Garcia (Spain, Offline)"
