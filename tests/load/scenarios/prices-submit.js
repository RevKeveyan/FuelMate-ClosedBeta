import http from 'k6/http';
import { check, sleep } from 'k6';
import { baseUrl, thresholds } from '../config/thresholds.js';

export function setup() {
  const loginRes = http.post(
    `${baseUrl}/api/v1/auth/login`,
    JSON.stringify({ email: 'user@test.com', password: 'User123456' }),
    { headers: { 'Content-Type': 'application/json' } },
  );
  const token = loginRes.json('accessToken');
  const stationsRes = http.get(
    `${baseUrl}/api/v1/stations?lat=40.1772&lng=44.5035&radius=10000`,
    { headers: { Authorization: `Bearer ${token}` } },
  );
  const stations = stationsRes.json();
  const fuelTypesRes = http.get(`${baseUrl}/api/v1/fuel-types`);
  const fuelTypes = fuelTypesRes.json();
  return {
    token,
    stationId: stations[0]?.id,
    fuelTypeId: fuelTypes.find((f) => f.code === 'AI-95')?.id ?? fuelTypes[0]?.id,
  };
}

export const options = {
  vus: 5,
  duration: '30s',
  thresholds: thresholds.prices,
};

export default function (data) {
  if (!data.stationId || !data.fuelTypeId) return;
  const price = 470 + Math.floor(Math.random() * 10);
  const res = http.post(
    `${baseUrl}/api/v1/stations/${data.stationId}/prices`,
    JSON.stringify({ fuelTypeId: data.fuelTypeId, price }),
    {
      headers: {
        'Content-Type': 'application/json',
        Authorization: `Bearer ${data.token}`,
      },
    },
  );
  check(res, {
    'status is 201': (r) => r.status === 201,
  });
  sleep(0.5);
}
