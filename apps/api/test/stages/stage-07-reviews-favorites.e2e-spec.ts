import { INestApplication } from '@nestjs/common';
import { PrismaClient } from '@prisma/client';
import request from 'supertest';
import { createTestApp } from '../helpers/app.factory';
import { authHeader, loginAs } from '../helpers/auth.helper';
import { disconnectSeedHelper } from '../helpers/seed.helper';

const prisma = new PrismaClient();

describe('Stage 07: Reviews and Favorites (e2e)', () => {
  let app: INestApplication;
  let stationId: string;
  let reviewId: string;

  beforeAll(async () => {
    app = await createTestApp();
    const user = await prisma.user.findUnique({ where: { email: 'user@test.com' } });
    const stations = await prisma.station.findMany({ orderBy: { name: 'asc' } });
    for (const station of stations) {
      const recentCount = await prisma.review.count({
        where: {
          stationId: station.id,
          userId: user!.id,
          createdAt: { gte: new Date(Date.now() - 24 * 60 * 60 * 1000) },
        },
      });
      if (recentCount < 3) {
        stationId = station.id;
        break;
      }
    }
    if (!stationId) {
      stationId = stations[stations.length - 1].id;
    }
  });

  afterAll(async () => {
    await app.close();
    await prisma.$disconnect();
    await disconnectSeedHelper();
  });

  it('POST /stations/:id/reviews creates review', async () => {
    const { accessToken } = await loginAs(app, 'user');
    const res = await request(app.getHttpServer())
      .post(`/api/v1/stations/${stationId}/reviews`)
      .set(authHeader(accessToken))
      .send({
        quality: 4,
        service: 4,
        cleanliness: 5,
        speed: 4,
        price: 3,
        overall: 4,
        text: `Stage 07 review ${Date.now()}`,
      })
      .expect(201);
    reviewId = res.body.id;
    expect(res.body.overall).toBe(4);
  });

  it('GET /stations/:id/reviews lists reviews', async () => {
    const res = await request(app.getHttpServer())
      .get(`/api/v1/stations/${stationId}/reviews`)
      .expect(200);
    expect(Array.isArray(res.body)).toBe(true);
    expect(res.body.some((r: { id: string }) => r.id === reviewId)).toBe(true);
  });

  it('POST /reviews/:id/report reports review', async () => {
    const { accessToken } = await loginAs(app, 'new_user');
    await request(app.getHttpServer())
      .post(`/api/v1/reviews/${reviewId}/report`)
      .set(authHeader(accessToken))
      .send({ reason: 'spam' })
      .expect(201);
  });

  it('favorites add, list, remove', async () => {
    const { accessToken } = await loginAs(app, 'new_user');
    await request(app.getHttpServer())
      .post(`/api/v1/favorites/stations/${stationId}`)
      .set(authHeader(accessToken))
      .expect(201);

    const list = await request(app.getHttpServer())
      .get('/api/v1/favorites/stations')
      .set(authHeader(accessToken))
      .expect(200);
    expect(list.body.some((f: { station: { id: string } }) => f.station.id === stationId)).toBe(true);

    await request(app.getHttpServer())
      .delete(`/api/v1/favorites/stations/${stationId}`)
      .set(authHeader(accessToken))
      .expect(200);
  });
});
