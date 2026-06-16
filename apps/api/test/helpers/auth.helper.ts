import { INestApplication } from '@nestjs/common';
import request from 'supertest';

export const TEST_USERS = {
  user: { email: 'user@test.com', password: 'User123456' },
  moderator: { email: 'moderator@test.com', password: 'Moderator123456' },
  admin: { email: 'admin@test.com', password: 'Admin123456' },
  new_user: { email: 'newuser@test.com', password: 'User123456' },
  bad_user: { email: 'baduser@test.com', password: 'User123456' },
} as const;

export type TestUserRole = keyof typeof TEST_USERS;

export interface AuthTokens {
  accessToken: string;
  refreshToken: string;
}

export async function loginAs(
  app: INestApplication,
  role: TestUserRole,
): Promise<AuthTokens> {
  const credentials = TEST_USERS[role];
  const res = await request(app.getHttpServer())
    .post('/api/v1/auth/login')
    .send(credentials)
    .expect(201);

  return {
    accessToken: res.body.accessToken,
    refreshToken: res.body.refreshToken,
  };
}

export function authHeader(token: string): { Authorization: string } {
  return { Authorization: `Bearer ${token}` };
}
