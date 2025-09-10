#!/bin/bash

# Test script for Go CRUD API
# Make sure the server is running before executing this script

BASE_URL="http://localhost:8080"
API_URL="$BASE_URL/api/v1/users"

echo "🚀 Testing Go CRUD API"
echo "======================"

# Test health endpoint
echo "1. Testing health endpoint..."
curl -s "$BASE_URL/health" | jq .
echo ""

# Test creating a user
echo "2. Creating a user..."
USER_RESPONSE=$(curl -s -X POST "$API_URL" \
  -H "Content-Type: application/json" \
  -d '{
    "name": "John Doe",
    "email": "johnabc@example.com",
    "age": 30
  }')
echo "$USER_RESPONSE" | jq .
USER_ID=$(echo "$USER_RESPONSE" | jq -r '.user.id')
echo ""

# Test getting all users
echo "3. Getting all users..."
curl -s "$API_URL" | jq .
echo ""

# Test getting user by ID
echo "4. Getting user by ID ($USER_ID)..."
curl -s "$API_URL/$USER_ID" | jq .
echo ""

# Test updating user
echo "5. Updating user ($USER_ID)..."
curl -s -X PUT "$API_URL/$USER_ID" \
  -H "Content-Type: application/json" \
  -d '{
    "name": "John Smith",
    "age": 31
  }' | jq .
echo ""

# Test getting updated user
echo "6. Getting updated user..."
curl -s "$API_URL/$USER_ID" | jq .
echo ""

# Test creating another user
echo "7. Creating another user..."
curl -s -X POST "$API_URL" \
  -H "Content-Type: application/json" \
  -d '{
    "name": "Jane Doe",
    "email": "janegvvvvb@example.com",
    "age": 25
  }' | jq .
echo ""

# Test getting all users again
echo "8. Getting all users (should have 2)..."
curl -s "$API_URL" | jq .
echo ""

# Test deleting first user
echo "9. Deleting user ($USER_ID)..."
curl -s -X DELETE "$API_URL/$USER_ID" | jq .
echo ""

# Test getting all users after deletion
echo "10. Getting all users (should have 1)..."
curl -s "$API_URL" | jq .
echo ""

echo "✅ API testing completed!"
