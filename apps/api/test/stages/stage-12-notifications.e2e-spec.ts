import { INestApplication } from '@nestjs/common';
import { PrismaClient } from '@prisma/client';
import request from 'supertest';
import { createTestApp } from '../helpers/app.factory';
import { authHeader, loginAs } from '../helpers/auth.helper';
import { disconnectSeedHelper } from '../helpers/seed.helper';

const prisma = new PrismaClient();

describe('Stage 12: Notifications (e2e)', () => {
  let app: INestApplication;
  let userToken: string;
  let adminToken: string;
  let userId: string;

  beforeAll(async () => {
    app = await createTestApp();
    const userAuth = await loginAs(app, 'user');
    const adminAuth = await loginAs(app, 'admin');
    userToken = userAuth.accessToken;
    adminToken = adminAuth.accessToken;
    const user = await prisma.user.findUnique({ where: { email: 'user@test.com' } });
    userId = user!.id;
  });

  afterAll(async () => {
    await app.close();
    await prisma.$disconnect();
    await disconnectSeedHelper();
  });

  it('POST /devices/fcm-token saves token', async () => {
    const res = await request(app.getHttpServer())
      .post('/api/v1/devices/fcm-token')
      .set(authHeader(userToken))
      .send({ fcmToken: 'stage12-test-token', platform: 'android' })
      .expect(201);
    expect(res.body.fcmToken).toBe('stage12-test-token');
  });

  it('PATCH /notification-settings updates settings', async () => {
    const res = await request(app.getHttpServer())
      .patch('/api/v1/notification-settings')
      .set(authHeader(userToken))
      .send({ priceChanged: true, achievement: false })
      .expect(200);
    expect(res.body.priceChanged).toBe(true);
    expect(res.body.achievement).toBe(false);
  });

  it('POST /admin/notifications/test creates notification log', async () => {
    const before = await prisma.notificationLog.count({ where: { userId } });
    await request(app.getHttpServer())
      .post('/api/v1/admin/notifications/test')
      .set(authHeader(adminToken))
      .send({ userId, title: 'Stage 12', body: 'Test notification' })
      .expect(201);
    const after = await prisma.notificationLog.count({ where: { userId } });
    expect(after).toBeGreaterThan(before);
  });
});
