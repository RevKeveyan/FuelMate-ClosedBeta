import { INestApplication } from '@nestjs/common';
import request from 'supertest';
import { createTestApp } from '../helpers/app.factory';
import { authHeader, loginAs } from '../helpers/auth.helper';

describe('Stage 01: Auth (e2e)', () => {
  let app: INestApplication;
  let refreshToken: string;

  beforeAll(async () => {
    app = await createTestApp();
  });

  afterAll(async () => {
    await app.close();
  });

  it('POST /auth/register creates user', async () => {
    const email = `stage01-${Date.now()}@test.com`;
    const res = await request(app.getHttpServer())
      .post('/api/v1/auth/register')
      .send({
        email,
        password: 'User123456',
        displayName: 'Stage 01 User',
      })
      .expect(201);
    expect(res.body.accessToken).toBeDefined();
    expect(res.body.refreshToken).toBeDefined();
  });

  it('POST /auth/login valid credentials', async () => {
    const res = await request(app.getHttpServer())
      .post('/api/v1/auth/login')
      .send({ email: 'user@test.com', password: 'User123456' })
      .expect(201);
    expect(res.body.accessToken).toBeDefined();
    refreshToken = res.body.refreshToken;
  });

  it('POST /auth/login wrong password returns 401', () => {
    return request(app.getHttpServer())
      .post('/api/v1/auth/login')
      .send({ email: 'user@test.com', password: 'wrong' })
      .expect(401);
  });

  it('GET /users/me with token', async () => {
    const { accessToken } = await loginAs(app, 'user');
    const res = await request(app.getHttpServer())
      .get('/api/v1/users/me')
      .set(authHeader(accessToken))
      .expect(200);
    expect(res.body.email).toBe('user@test.com');
  });

  it('POST /auth/refresh rotates tokens', async () => {
    const login = await request(app.getHttpServer())
      .post('/api/v1/auth/login')
      .send({ email: 'user@test.com', password: 'User123456' });
    const res = await request(app.getHttpServer())
      .post('/api/v1/auth/refresh')
      .send({ refreshToken: login.body.refreshToken })
      .expect(201);
    expect(res.body.accessToken).toBeDefined();
    refreshToken = res.body.refreshToken;
  });

  it('POST /auth/logout invalidates refresh token', async () => {
    await request(app.getHttpServer())
      .post('/api/v1/auth/logout')
      .send({ refreshToken })
      .expect(201);
    await request(app.getHttpServer())
      .post('/api/v1/auth/refresh')
      .send({ refreshToken })
      .expect(401);
  });

  it('user cannot access admin fuel-types create', async () => {
    const { accessToken } = await loginAs(app, 'user');
    await request(app.getHttpServer())
      .post('/api/v1/admin/fuel-types')
      .set(authHeader(accessToken))
      .send({
        code: 'TEST-FUEL',
        nameRu: 'Test',
        nameEn: 'Test',
        nameHy: 'Test',
      })
      .expect(403);
  });
});
