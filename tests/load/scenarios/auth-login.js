import http from 'k6/http';
import { check, sleep } from 'k6';
import { baseUrl, thresholds } from '../config/thresholds.js';

export const options = {
  vus: 15,
  duration: '30s',
  thresholds: thresholds.auth,
};

export default function () {
  const res = http.post(
    `${baseUrl}/api/v1/auth/login`,
    JSON.stringify({ email: 'user@test.com', password: 'User123456' }),
    { headers: { 'Content-Type': 'application/json' } },
  );
  check(res, {
    'status is 201': (r) => r.status === 201,
    'has access token': (r) => r.json('accessToken') !== undefined,
  });
  sleep(0.3);
}
