import http from 'k6/http';
import { check, sleep } from 'k6';
import { Rate, Trend } from 'k6/metrics';

// Custom metrics
export let errorRate = new Rate('errors');
export let responseTime = new Trend('response_time');

// Test configuration
export let options = {
  stages: [
    { duration: '30s', target: 10 },  // Ramp up to 10 users
    { duration: '1m', target: 10 },   // Stay at 10 users
    { duration: '30s', target: 50 },  // Ramp up to 50 users
    { duration: '2m', target: 50 },   // Stay at 50 users
    { duration: '30s', target: 0 },   // Ramp down to 0 users
  ],
  thresholds: {
    http_req_duration: ['p(95)<500'], // 95% of requests must complete below 500ms
    http_req_failed: ['rate<0.1'],    // Error rate must be below 10%
    errors: ['rate<0.1'],             // Custom error rate must be below 10%
  },
};

const BASE_URL = __ENV.BASE_URL || 'http://localhost:8085';

export default function() {
  // Test data
  const testUsers = [
    { name: 'John Doe', email: `john${Math.random()}@example.com`, age: 30, phone: '1234567890' },
    { name: 'Jane Smith', email: `jane${Math.random()}@example.com`, age: 25, phone: '0987654321' },
    { name: 'Bob Johnson', email: `bob${Math.random()}@example.com`, age: 35, phone: '5555555555' },
  ];

  const user = testUsers[Math.floor(Math.random() * testUsers.length)];

  // Test scenarios
  const scenarios = [
    () => testHealthCheck(),
    () => testCreateUser(user),
    () => testGetUsers(),
    () => testGetUserById(),
    () => testUpdateUser(),
    () => testDeleteUser(),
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

function testCreateUser(user) {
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

  // Store user ID for other tests
  if (success) {
    const body = JSON.parse(response.body);
    __ENV.USER_ID = body.user.id;
  }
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

function testGetUserById() {
  // First get all users to find existing IDs
  const getUsersResponse = http.get(`${BASE_URL}/api/v1/users`);
  let userId = null;

  if (getUsersResponse.status === 200) {
    const body = JSON.parse(getUsersResponse.body);
    if (body.users && body.users.length > 0) {
      // Use a random existing user ID
      const randomUser = body.users[Math.floor(Math.random() * body.users.length)];
      userId = randomUser.id;
    }
  }

  // If no users found, use a small random ID (1-5) which is more likely to exist
  if (!userId) {
    userId = Math.floor(Math.random() * 5) + 1;
  }

  const response = http.get(`${BASE_URL}/api/v1/users/${userId}`);

  const success = check(response, {
    'get user by id status is 200 or 404': (r) => r.status === 200 || r.status === 404,
    'get user by id response time < 200ms': (r) => r.timings.duration < 200,
  });

  errorRate.add(!success);
  responseTime.add(response.timings.duration);
}

function testUpdateUser() {
  // First get all users to find existing IDs
  const getUsersResponse = http.get(`${BASE_URL}/api/v1/users`);
  let userId = null;

  if (getUsersResponse.status === 200) {
    const body = JSON.parse(getUsersResponse.body);
    if (body.users && body.users.length > 0) {
      // Use a random existing user ID
      const randomUser = body.users[Math.floor(Math.random() * body.users.length)];
      userId = randomUser.id;
    }
  }

  // If no users found, use a small random ID (1-5) which is more likely to exist
  if (!userId) {
    userId = Math.floor(Math.random() * 5) + 1;
  }

  const payload = JSON.stringify({
    name: 'Updated Name',
    age: 31,
  });
  const params = {
    headers: { 'Content-Type': 'application/json' },
  };

  const response = http.put(`${BASE_URL}/api/v1/users/${userId}`, payload, params);
  const success = check(response, {
    'update user status is 200 or 404': (r) => r.status === 200 || r.status === 404,
    'update user response time < 400ms': (r) => r.timings.duration < 400,
  });

  errorRate.add(!success);
  responseTime.add(response.timings.duration);
}

function testDeleteUser() {
  // First get all users to find existing IDs
  const getUsersResponse = http.get(`${BASE_URL}/api/v1/users`);
  let userId = null;

  if (getUsersResponse.status === 200) {
    const body = JSON.parse(getUsersResponse.body);
    if (body.users && body.users.length > 0) {
      // Use a random existing user ID
      const randomUser = body.users[Math.floor(Math.random() * body.users.length)];
      userId = randomUser.id;
    }
  }

  // If no users found, use a small random ID (1-5) which is more likely to exist
  if (!userId) {
    userId = Math.floor(Math.random() * 5) + 1;
  }

  const response = http.del(`${BASE_URL}/api/v1/users/${userId}`);

  const success = check(response, {
    'delete user status is 200 or 404': (r) => r.status === 200 || r.status === 404,
    'delete user response time < 300ms': (r) => r.timings.duration < 300,
  });

  errorRate.add(!success);
  responseTime.add(response.timings.duration);
}
