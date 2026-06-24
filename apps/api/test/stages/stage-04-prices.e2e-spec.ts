import { INestApplication } from '@nestjs/common';
import request from 'supertest';
import { PrismaClient } from '@prisma/client';
import { createTestApp } from '../helpers/app.factory';
import { authHeader, loginAs } from '../helpers/auth.helper';
import { disconnectSeedHelper, getFuelTypeId, getSeededStationId } from '../helpers/seed.helper';

describe('Stage 04: Prices (e2e)', () => {
  let app: INestApplication;
  let stationId: string;
  let fuelTypeId: string;
  const prisma = new PrismaClient();

  beforeAll(async () => {
    app = await createTestApp();
    stationId = await getSeededStationId();
    fuelTypeId = await getFuelTypeId();
  });

  afterAll(async () => {
    await app.close();
    await prisma.$disconnect();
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

  it('rejects second price submit within freshness window', async () => {
    const gulfStationId = await getSeededStationId('Gulf Yerevan South');
    const lpgFuelTypeId = await getFuelTypeId('LPG');
    const { accessToken } = await loginAs(app, 'user');

    await prisma.priceReport.updateMany({
      where: {
        stationId: gulfStationId,
        fuelTypeId: lpgFuelTypeId,
        status: { in: ['PUBLISHED', 'CONFIRMED'] },
      },
      data: { status: 'EXPIRED' },
    });

    await request(app.getHttpServer())
      .post(`/api/v1/stations/${gulfStationId}/prices`)
      .set(authHeader(accessToken))
      .send({ fuelTypeId: lpgFuelTypeId, price: 290 })
      .expect(201);

    const blocked = await request(app.getHttpServer())
      .post(`/api/v1/stations/${gulfStationId}/prices`)
      .set(authHeader(accessToken))
      .send({ fuelTypeId: lpgFuelTypeId, price: 295 })
      .expect(409);

    expect(blocked.body.message).toBe('price_recently_updated');
    expect(blocked.body.retryAfter).toBeDefined();
  });

  it('allows price submit after freshness window', async () => {
    const gulfStationId = await getSeededStationId('Gulf Yerevan South');
    const lpgFuelTypeId = await getFuelTypeId('LPG');
    const { accessToken } = await loginAs(app, 'user');

    await prisma.priceReport.updateMany({
      where: {
        stationId: gulfStationId,
        fuelTypeId: lpgFuelTypeId,
        status: { in: ['PUBLISHED', 'CONFIRMED'] },
      },
      data: { status: 'EXPIRED' },
    });

    await request(app.getHttpServer())
      .post(`/api/v1/stations/${gulfStationId}/prices`)
      .set(authHeader(accessToken))
      .send({ fuelTypeId: lpgFuelTypeId, price: 288 })
      .expect(201);

    await prisma.priceReport.updateMany({
      where: { stationId: gulfStationId, fuelTypeId: lpgFuelTypeId },
      data: { reportedAt: new Date(Date.now() - 9 * 60 * 60 * 1000) },
    });

    const res = await request(app.getHttpServer())
      .post(`/api/v1/stations/${gulfStationId}/prices`)
      .set(authHeader(accessToken))
      .send({ fuelTypeId: lpgFuelTypeId, price: 292 })
      .expect(201);

    expect(Number(res.body.price)).toBe(292);
  });
});
