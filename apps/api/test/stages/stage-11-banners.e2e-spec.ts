import { INestApplication } from '@nestjs/common';
import request from 'supertest';
import { createTestApp } from '../helpers/app.factory';
import { authHeader, loginAs } from '../helpers/auth.helper';
import { disconnectSeedHelper } from '../helpers/seed.helper';

describe('Stage 11: Banners (e2e)', () => {
  let app: INestApplication;
  let userToken: string;

  beforeAll(async () => {
    app = await createTestApp();
    const auth = await loginAs(app, 'user');
    userToken = auth.accessToken;
  });

  afterAll(async () => {
    await app.close();
    await disconnectSeedHelper();
  });

  it('GET /banners/home returns banners', async () => {
    const res = await request(app.getHttpServer())
      .get('/api/v1/banners/home')
      .query({ lat: 40.1772, lng: 44.5035 })
      .set(authHeader(userToken))
      .expect(200);
    expect(Array.isArray(res.body)).toBe(true);
  });

  it('GET /banners/profile returns banners', async () => {
    const res = await request(app.getHttpServer())
      .get('/api/v1/banners/profile')
      .set(authHeader(userToken))
      .expect(200);
    expect(Array.isArray(res.body)).toBe(true);
  });

  it('PATCH /banners/settings disables banners', async () => {
    const res = await request(app.getHttpServer())
      .patch('/api/v1/banners/settings')
      .set(authHeader(userToken))
      .send({ usefulBanners: false, partnerBanners: false })
      .expect(200);
    expect(res.body.usefulBanners).toBe(false);
    expect(res.body.partnerBanners).toBe(false);
  });
});
