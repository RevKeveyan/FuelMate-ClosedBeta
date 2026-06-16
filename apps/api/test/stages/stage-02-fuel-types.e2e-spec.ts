import { INestApplication } from '@nestjs/common';
import request from 'supertest';
import { createTestApp } from '../helpers/app.factory';
import { authHeader, loginAs } from '../helpers/auth.helper';

describe('Stage 02: Fuel Types (e2e)', () => {
  let app: INestApplication;
  let adminToken: string;
  let createdId: string;

  beforeAll(async () => {
    app = await createTestApp();
    const auth = await loginAs(app, 'admin');
    adminToken = auth.accessToken;
  });

  afterAll(async () => {
    if (createdId) {
      await request(app.getHttpServer())
        .delete(`/api/v1/admin/fuel-types/${createdId}`)
        .set(authHeader(adminToken));
    }
    await app.close();
  });

  it('GET /fuel-types is public', async () => {
    const res = await request(app.getHttpServer()).get('/api/v1/fuel-types').expect(200);
    expect(Array.isArray(res.body)).toBe(true);
    expect(res.body.length).toBeGreaterThanOrEqual(9);
    expect(res.body.some((f: { code: string }) => f.code === 'AI-95')).toBe(true);
  });

  it('admin can create fuel type', async () => {
    const code = `STAGE02-${Date.now()}`;
    const res = await request(app.getHttpServer())
      .post('/api/v1/admin/fuel-types')
      .set(authHeader(adminToken))
      .send({
        code,
        nameRu: 'Тест',
        nameEn: 'Test',
        nameHy: 'Փորձ',
        unit: 'liter',
        sortOrder: 99,
      })
      .expect(201);
    createdId = res.body.id;
    expect(res.body.code).toBe(code);
  });

  it('duplicate code returns 409', async () => {
    await request(app.getHttpServer())
      .post('/api/v1/admin/fuel-types')
      .set(authHeader(adminToken))
      .send({
        code: 'AI-95',
        nameRu: 'Dup',
        nameEn: 'Dup',
        nameHy: 'Dup',
      })
      .expect(409);
  });

  it('user cannot create fuel type', async () => {
    const { accessToken } = await loginAs(app, 'user');
    await request(app.getHttpServer())
      .post('/api/v1/admin/fuel-types')
      .set(authHeader(accessToken))
      .send({
        code: 'USER-FUEL',
        nameRu: 'User',
        nameEn: 'User',
        nameHy: 'User',
      })
      .expect(403);
  });
});
