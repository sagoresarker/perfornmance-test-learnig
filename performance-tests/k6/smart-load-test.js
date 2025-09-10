import http from 'k6/http';
import { check, sleep } from 'k6';
import { Rate, Trend } from 'k6/metrics';

// Custom metrics
export let errorRate = new Rate('errors');
export let responseTime = new Trend('response_time');

// Test configuration
export let options = {
  stages: [
    { duration: '30s', target: 5 },   // Ramp up to 5 users
    { duration: '1m', target: 5 },    // Stay at 5 users
    { duration: '30s', target: 20 },  // Ramp up to 20 users
    { duration: '2m', target: 20 },   // Stay at 20 users
    { duration: '30s', target: 0 },   // Ramp down to 0 users
  ],
  thresholds: {
    http_req_duration: ['p(95)<500'], // 95% of requests must complete below 500ms
    http_req_failed: ['rate<0.1'],    // Error rate must be below 10%
    errors: ['rate<0.1'],             // Custom error rate must be below 10%
  },
};

const BASE_URL = __ENV.BASE_URL || 'http://localhost:8085';

// Global variables to store created user IDs
let createdUserIds = [];

export function setup() {
  // Setup phase: Create some initial users
  console.log('Setting up test data...');

  for (let i = 0; i < 10; i++) {
    const user = {
      name: `Setup User ${i + 1}`,
      email: `setup${i + 1}${Math.random().toString(36).substr(2, 5)}@example.com`,
      age: Math.floor(Math.random() * 50) + 18,
      phone: Math.floor(Math.random() * 9000000000) + 1000000000,
      status: 'active'
    };

    const payload = JSON.stringify(user);
    const params = {
      headers: { 'Content-Type': 'application/json' },
    };

    const response = http.post(`${BASE_URL}/api/v1/users`, payload, params);

    if (response.status === 201) {
      const body = JSON.parse(response.body);
      if (body.user && body.user.id) {
        createdUserIds.push(body.user.id);
      }
    }

    sleep(0.1); // Small delay between creations
  }

  console.log(`Created ${createdUserIds.length} users for testing`);
  return { userIds: createdUserIds };
}

export default function(data) {
  // Test scenarios
  const scenarios = [
    () => testHealthCheck(),
    () => testCreateUser(),
    () => testGetUsers(),
    () => testGetUserById(data.userIds),
    () => testUpdateUser(data.userIds),
    () => testDeleteUser(data.userIds),
  ];

  // Run random scenario
  const scenario = scenarios[Math.floor(Math.random() * scenarios.length)];
  scenario();

  sleep(1);
}

function testHealthCheck() {
  const response = http.get(`${BASE_URL}/health`);
  const success = check(response, {
    'health check status is 200': (r) => r.status === 200,
    'health check response time < 100ms': (r) => r.timings.duration < 100,
  });

  errorRate.add(!success);
  responseTime.add(response.timings.duration);
}

function testCreateUser() {
  const user = {
    name: `Load Test User ${Math.floor(Math.random() * 10000)}`,
    email: `loadtest${Math.floor(Math.random() * 10000)}@example.com`,
    age: Math.floor(Math.random() * 50) + 18,
    phone: Math.floor(Math.random() * 9000000000) + 1000000000,
    status: 'active'
  };

  const payload = JSON.stringify(user);
  const params = {
    headers: { 'Content-Type': 'application/json' },
  };

  const response = http.post(`${BASE_URL}/api/v1/users`, payload, params);
  const success = check(response, {
    'create user status is 201': (r) => r.status === 201,
    'create user response time < 500ms': (r) => r.timings.duration < 500,
    'create user returns user data': (r) => {
      const body = JSON.parse(r.body);
      return body.user && body.user.id;
    },
  });

  errorRate.add(!success);
  responseTime.add(response.timings.duration);
}

function testGetUsers() {
  const response = http.get(`${BASE_URL}/api/v1/users`);
  const success = check(response, {
    'get users status is 200': (r) => r.status === 200,
    'get users response time < 300ms': (r) => r.timings.duration < 300,
    'get users returns array': (r) => {
      const body = JSON.parse(r.body);
      return Array.isArray(body.users);
    },
  });

  errorRate.add(!success);
  responseTime.add(response.timings.duration);
}

function testGetUserById(userIds) {
  if (!userIds || userIds.length === 0) {
    // If no user IDs available, skip this test
    return;
  }

  const userId = userIds[Math.floor(Math.random() * userIds.length)];
  const response = http.get(`${BASE_URL}/api/v1/users/${userId}`);

  const success = check(response, {
    'get user by id status is 200': (r) => r.status === 200,
    'get user by id response time < 200ms': (r) => r.timings.duration < 200,
  });

  errorRate.add(!success);
  responseTime.add(response.timings.duration);
}

function testUpdateUser(userIds) {
  if (!userIds || userIds.length === 0) {
    // If no user IDs available, skip this test
    return;
  }

  const userId = userIds[Math.floor(Math.random() * userIds.length)];
  const payload = JSON.stringify({
    name: `Updated User ${Math.floor(Math.random() * 10000)}`,
    age: Math.floor(Math.random() * 50) + 18,
  });
  const params = {
    headers: { 'Content-Type': 'application/json' },
  };

  const response = http.put(`${BASE_URL}/api/v1/users/${userId}`, payload, params);
  const success = check(response, {
    'update user status is 200': (r) => r.status === 200,
    'update user response time < 400ms': (r) => r.timings.duration < 400,
  });

  errorRate.add(!success);
  responseTime.add(response.timings.duration);
}

function testDeleteUser(userIds) {
  if (!userIds || userIds.length === 0) {
    // If no user IDs available, skip this test
    return;
  }

  const userId = userIds[Math.floor(Math.random() * userIds.length)];
  const response = http.del(`${BASE_URL}/api/v1/users/${userId}`);

  const success = check(response, {
    'delete user status is 200': (r) => r.status === 200,
    'delete user response time < 300ms': (r) => r.timings.duration < 300,
  });

  errorRate.add(!success);
  responseTime.add(response.timings.duration);
}
