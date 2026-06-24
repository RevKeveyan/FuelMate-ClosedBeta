import { INestApplication } from '@nestjs/common';
import request from 'supertest';
import { createTestApp } from '../helpers/app.factory';
import { disconnectSeedHelper, getSeededStationId } from '../helpers/seed.helper';

describe('Stage 03: Stations (e2e)', () => {
  let app: INestApplication;
  let stationId: string;

  beforeAll(async () => {
    app = await createTestApp();
    stationId = await getSeededStationId();
  });

  afterAll(async () => {
    await app.close();
    await disconnectSeedHelper();
  });

  it('GET /stations returns nearby stations sorted by distance', async () => {
    const res = await request(app.getHttpServer())
      .get('/api/v1/stations')
      .query({ lat: 40.1772, lng: 44.5035, radius: 10000 })
      .expect(200);
    expect(Array.isArray(res.body)).toBe(true);
    expect(res.body.length).toBeGreaterThan(0);
    const distances = res.body.map((s: { distanceM: number }) => s.distanceM);
    for (let i = 1; i < distances.length; i++) {
      expect(distances[i]).toBeGreaterThanOrEqual(distances[i - 1]);
    }
  });

  it('GET /stations filters by fuelType code', async () => {
    const res = await request(app.getHttpServer())
      .get('/api/v1/stations')
      .query({ lat: 40.1772, lng: 44.5035, radius: 50000, fuelType: 'AI-95' })
      .expect(200);
    expect(res.body.length).toBeGreaterThan(0);
    expect(res.body[0]).toHaveProperty('name');
    expect(res.body[0]).toHaveProperty('distanceM');
    expect(res.body[0]).toHaveProperty('reviewCount');
  });

  it('GET /stations filters by fuelType and brand combined', async () => {
    const res = await request(app.getHttpServer())
      .get('/api/v1/stations')
      .query({ lat: 40.1772, lng: 44.5035, radius: 50000, fuelType: 'LPG', brand: 'Gulf' })
      .expect(200);
    expect(res.body.length).toBeGreaterThan(0);
    for (const station of res.body) {
      expect(station.brand).toMatch(/gulf/i);
    }
    const allLpg = await request(app.getHttpServer())
      .get('/api/v1/stations')
      .query({ lat: 40.1772, lng: 44.5035, radius: 50000, fuelType: 'LPG' })
      .expect(200);
    expect(res.body.length).toBeLessThanOrEqual(allLpg.body.length);
  });

  it('GET /stations invalid coords returns 400', async () => {
    await request(app.getHttpServer())
      .get('/api/v1/stations')
      .query({ lat: 999, lng: 44.5035 })
      .expect(400);
  });

  it('GET /stations/:id returns station details', async () => {
    const res = await request(app.getHttpServer())
      .get(`/api/v1/stations/${stationId}`)
      .expect(200);
    expect(res.body.id).toBe(stationId);
    expect(res.body.name).toBe('Yerevan Center Fuel 1');
  });
});
