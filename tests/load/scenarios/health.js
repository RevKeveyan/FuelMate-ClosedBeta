import http from 'k6/http';
import { check, sleep } from 'k6';
import { baseUrl, thresholds } from '../config/thresholds.js';

export const options = {
  vus: 10,
  duration: '30s',
  thresholds: thresholds.health,
};

export default function () {
  const res = http.get(`${baseUrl}/api/v1/health`);
  check(res, {
    'status is 200': (r) => r.status === 200,
    'database connected': (r) => r.json('database') === 'connected',
  });
  sleep(0.1);
}
