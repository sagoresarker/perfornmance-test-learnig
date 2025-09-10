import http from 'k6/http';
import { check, sleep } from 'k6';
import { Rate, Trend } from 'k6/metrics';

// Custom metrics
export let errorRate = new Rate('errors');
export let responseTime = new Trend('response_time');

// Spike test configuration - sudden traffic spikes
export let options = {
  stages: [
    { duration: '30s', target: 10 },   // Normal load
    { duration: '1m', target: 10 },    // Stay at normal load
    { duration: '10s', target: 200 },  // Sudden spike to 200 users
    { duration: '1m', target: 200 },   // Stay at spike load
    { duration: '10s', target: 10 },   // Sudden drop back to normal
    { duration: '1m', target: 10 },    // Stay at normal load
    { duration: '10s', target: 500 },  // Another spike to 500 users
    { duration: '30s', target: 500 },  // Stay at spike load
    { duration: '10s', target: 0 },    // Ramp down to 0
  ],
  thresholds: {
    http_req_duration: ['p(95)<2000'], // 95% of requests must complete below 2000ms
    http_req_failed: ['rate<0.3'],     // Error rate must be below 30%
    errors: ['rate<0.3'],              // Custom error rate must be below 30%
  },
};

const BASE_URL = __ENV.BASE_URL || 'http://localhost:8085';

export default function() {
  // Test data
  const testUsers = [
    { name: 'Spike User 1', email: `spike1${Math.random()}@example.com`, age: 30, phone: '1111111111' },
    { name: 'Spike User 2', email: `spike2${Math.random()}@example.com`, age: 25, phone: '2222222222' },
    { name: 'Spike User 3', email: `spike3${Math.random()}@example.com`, age: 35, phone: '3333333333' },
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

  sleep(0.2); // Very short sleep for spike testing
}

function testHealthCheck() {
  const response = http.get(`${BASE_URL}/health`);
  const success = check(response, {
    'health check status is 200': (r) => r.status === 200,
    'health check response time < 500ms': (r) => r.timings.duration < 500,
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
    'create user response time < 2000ms': (r) => r.timings.duration < 2000,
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
    'get users response time < 1500ms': (r) => r.timings.duration < 1500,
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
    'get user by id response time < 1000ms': (r) => r.timings.duration < 1000,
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
    name: `Spike Updated ${Math.random()}`,
    age: Math.floor(Math.random() * 50) + 20,
  });
  const params = {
    headers: { 'Content-Type': 'application/json' },
  };

  const response = http.put(`${BASE_URL}/api/v1/users/${userId}`, payload, params);
  const success = check(response, {
    'update user status is 200 or 404': (r) => r.status === 200 || r.status === 404,
    'update user response time < 1500ms': (r) => r.timings.duration < 1500,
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
    'delete user response time < 1000ms': (r) => r.timings.duration < 1000,
  });

  errorRate.add(!success);
  responseTime.add(response.timings.duration);
}
