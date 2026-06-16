import { INestApplication } from '@nestjs/common';
import request from 'supertest';
import { createTestApp } from '../helpers/app.factory';
import { authHeader, loginAs } from '../helpers/auth.helper';
import { disconnectSeedHelper, getFuelTypeId, getSeededStationId } from '../helpers/seed.helper';

describe('Stage 04: Prices (e2e)', () => {
  let app: INestApplication;
  let stationId: string;
  let fuelTypeId: string;

  beforeAll(async () => {
    app = await createTestApp();
    stationId = await getSeededStationId();
    fuelTypeId = await getFuelTypeId();
  });

  afterAll(async () => {
    await app.close();
    await disconnectSeedHelper();
  });

  it('guest cannot submit price', async () => {
    await request(app.getHttpServer())
      .post(`/api/v1/stations/${stationId}/prices`)
      .send({ fuelTypeId, price: 480 })
      .expect(401);
  });

  it('authenticated user can submit price', async () => {
    const { accessToken } = await loginAs(app, 'user');
    const res = await request(app.getHttpServer())
      .post(`/api/v1/stations/${stationId}/prices`)
      .set(authHeader(accessToken))
      .send({ fuelTypeId, price: 472 })
      .expect(201);
    expect(Number(res.body.price)).toBe(472);
    expect(['PUBLISHED', 'PENDING_REVIEW', 'CONFIRMED']).toContain(res.body.status);
  });

  it('GET /stations/:id/prices/current returns prices', async () => {
    const { accessToken } = await loginAs(app, 'user');
    const res = await request(app.getHttpServer())
      .get(`/api/v1/stations/${stationId}/prices/current`)
      .set(authHeader(accessToken))
      .expect(200);
    expect(Array.isArray(res.body)).toBe(true);
    expect(res.body.length).toBeGreaterThan(0);
  });

  it('GET /prices/history returns history', async () => {
    const { accessToken } = await loginAs(app, 'user');
    const res = await request(app.getHttpServer())
      .get('/api/v1/prices/history')
      .query({ stationId, fuelTypeId })
      .set(authHeader(accessToken))
      .expect(200);
    expect(Array.isArray(res.body)).toBe(true);
  });
});
