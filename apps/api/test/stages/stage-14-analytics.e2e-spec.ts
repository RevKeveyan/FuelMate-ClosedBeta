import { INestApplication } from '@nestjs/common';
import request from 'supertest';
import { createTestApp } from '../helpers/app.factory';
import { authHeader, loginAs } from '../helpers/auth.helper';
import { disconnectSeedHelper } from '../helpers/seed.helper';

describe('Stage 14: Analytics (e2e)', () => {
  let app: INestApplication;
  let userToken: string;
  let adminToken: string;

  beforeAll(async () => {
    app = await createTestApp();
    const userAuth = await loginAs(app, 'user');
    const adminAuth = await loginAs(app, 'admin');
    userToken = userAuth.accessToken;
    adminToken = adminAuth.accessToken;
  });

  afterAll(async () => {
    await app.close();
    await disconnectSeedHelper();
  });

  it('POST /analytics/events tracks authenticated event', async () => {
    const res = await request(app.getHttpServer())
      .post('/api/v1/analytics/events')
      .set(authHeader(userToken))
      .send({ type: 'STATION_OPENED', payload: { stationId: 'test-station' } })
      .expect(201);
    expect(res.body.type).toBe('STATION_OPENED');
    expect(res.body.userId).toBeDefined();
    expect(JSON.stringify(res.body.payload)).not.toContain('user@test.com');
  });

  it('POST /analytics/events/anonymous tracks without user', async () => {
    const res = await request(app.getHttpServer())
      .post('/api/v1/analytics/events/anonymous')
      .send({ type: 'BANNER_CLICKED', payload: { bannerId: 'b1' } })
      .expect(201);
    expect(res.body.userId).toBeNull();
  });

  it('GET /admin/analytics/dashboard returns counts', async () => {
    const res = await request(app.getHttpServer())
      .get('/api/v1/admin/analytics/dashboard')
      .set(authHeader(adminToken))
      .expect(200);
    expect(res.body).toHaveProperty('stationOpened');
    expect(res.body).toHaveProperty('priceUpdated');
    expect(JSON.stringify(res.body)).not.toMatch(/@/);
  });

  it('user cannot access admin analytics dashboard', async () => {
    await request(app.getHttpServer())
      .get('/api/v1/admin/analytics/dashboard')
      .set(authHeader(userToken))
      .expect(403);
  });
});
