import { INestApplication } from '@nestjs/common';
import { PriceStatus, PrismaClient } from '@prisma/client';
import request from 'supertest';
import { createTestApp } from '../helpers/app.factory';
import { authHeader, loginAs } from '../helpers/auth.helper';
import { disconnectSeedHelper, getFuelTypeId, getSeededStationId } from '../helpers/seed.helper';

const prisma = new PrismaClient();

describe('Stage 06: Moderation (e2e)', () => {
  let app: INestApplication;
  let moderatorToken: string;

  beforeAll(async () => {
    app = await createTestApp();
    const auth = await loginAs(app, 'moderator');
    moderatorToken = auth.accessToken;
  });

  afterAll(async () => {
    await app.close();
    await prisma.$disconnect();
    await disconnectSeedHelper();
  });

  it('GET /moderation/prices lists pending prices', async () => {
    const res = await request(app.getHttpServer())
      .get('/api/v1/moderation/prices')
      .set(authHeader(moderatorToken))
      .expect(200);
    expect(Array.isArray(res.body)).toBe(true);
    expect(res.body.some((p: { status: string }) => p.status === 'PENDING_REVIEW')).toBe(true);
  });

  it('POST /moderation/prices/:id/approve updates status and audit log', async () => {
    const station2Id = await getSeededStationId('Yerevan Center Fuel 2');
    const pending = await prisma.priceReport.findFirst({
      where: {
        status: PriceStatus.PENDING_REVIEW,
        stationId: station2Id,
      },
      orderBy: { reportedAt: 'asc' },
    });
    expect(pending).toBeTruthy();

    const res = await request(app.getHttpServer())
      .post(`/api/v1/moderation/prices/${pending!.id}/approve`)
      .set(authHeader(moderatorToken))
      .expect(201);
    expect(res.body.status).toBe('CONFIRMED');

    const audit = await prisma.auditLog.findFirst({
      where: { entityId: pending!.id, action: 'price.approved' },
    });
    expect(audit).toBeTruthy();
  });

  it('POST /moderation/prices/:id/reject updates status', async () => {
    const stationId = await getSeededStationId('Yerevan South Fuel');
    const fuelTypeId = await getFuelTypeId();
    const { accessToken } = await loginAs(app, 'bad_user');

    const submitted = await request(app.getHttpServer())
      .post(`/api/v1/stations/${stationId}/prices`)
      .set(authHeader(accessToken))
      .send({ fuelTypeId, price: 800 })
      .expect(201);
    expect(submitted.body.status).toBe('PENDING_REVIEW');

    const res = await request(app.getHttpServer())
      .post(`/api/v1/moderation/prices/${submitted.body.id}/reject`)
      .set(authHeader(moderatorToken))
      .send({ reason: 'Price unrealistic' })
      .expect(201);
    expect(res.body.status).toBe('REJECTED');
  });

  it('user cannot access moderation endpoints', async () => {
    const { accessToken } = await loginAs(app, 'user');
    await request(app.getHttpServer())
      .get('/api/v1/moderation/prices')
      .set(authHeader(accessToken))
      .expect(403);
  });
});
