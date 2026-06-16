import http from 'k6/http';
import { check, sleep } from 'k6';
import { baseUrl, thresholds } from '../config/thresholds.js';

export const options = {
  vus: 20,
  duration: '30s',
  thresholds: thresholds.stations,
};

export default function () {
  const res = http.get(
    `${baseUrl}/api/v1/stations?lat=40.1772&lng=44.5035&radius=10000`,
  );
  check(res, {
    'status is 200': (r) => r.status === 200,
    'returns stations': (r) => Array.isArray(r.json()),
  });
  sleep(0.2);
}
