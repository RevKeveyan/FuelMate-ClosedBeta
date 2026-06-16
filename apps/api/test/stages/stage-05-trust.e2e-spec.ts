import { INestApplication } from '@nestjs/common';
import request from 'supertest';
import { createTestApp } from '../helpers/app.factory';
import { authHeader, loginAs } from '../helpers/auth.helper';
import { disconnectSeedHelper, getFuelTypeId, getSeededStationId } from '../helpers/seed.helper';

describe('Stage 05: Trust Logic (e2e)', () => {
  let app: INestApplication;
  let trustedStationId: string;
  let suspiciousStationId: string;
  let fuelTypeId: string;

  beforeAll(async () => {
    app = await createTestApp();
    trustedStationId = await getSeededStationId('Yerevan Center Fuel 1');
    suspiciousStationId = await getSeededStationId('Yerevan Center Fuel 2');
    fuelTypeId = await getFuelTypeId();
  });

  afterAll(async () => {
    await app.close();
    await disconnectSeedHelper();
  });

  it('trusted user small deviation gets PUBLISHED', async () => {
    const { accessToken } = await loginAs(app, 'user');
    const res = await request(app.getHttpServer())
      .post(`/api/v1/stations/${trustedStationId}/prices`)
      .set(authHeader(accessToken))
      .send({ fuelTypeId, price: 473 })
      .expect(201);
    expect(res.body.status).toBe('PUBLISHED');
  });

  it('low trust user gets PENDING_REVIEW', async () => {
    const { accessToken } = await loginAs(app, 'bad_user');
    const res = await request(app.getHttpServer())
      .post(`/api/v1/stations/${suspiciousStationId}/prices`)
      .set(authHeader(accessToken))
      .send({ fuelTypeId, price: 900 })
      .expect(201);
    expect(res.body.status).toBe('PENDING_REVIEW');
  });

  it('new user large deviation gets PENDING_REVIEW', async () => {
    const { accessToken } = await loginAs(app, 'new_user');
    const res = await request(app.getHttpServer())
      .post(`/api/v1/stations/${suspiciousStationId}/prices`)
      .set(authHeader(accessToken))
      .send({ fuelTypeId, price: 900 })
      .expect(201);
    expect(res.body.status).toBe('PENDING_REVIEW');
  });
});
