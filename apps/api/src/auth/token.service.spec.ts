import { JwtService } from '@nestjs/jwt';
import { ConfigService } from '@nestjs/config';
import { TokenService } from './token.service';

describe('TokenService', () => {
  const jwtService = new JwtService({ secret: 'test-secret' });
  const config = {
    get: (key: string, def?: string) => {
      const map: Record<string, string> = {
        JWT_ACCESS_TTL: '15m',
        JWT_REFRESH_TTL_DAYS: '30',
      };
      return map[key] ?? def;
    },
  } as ConfigService;

  const service = new TokenService(jwtService, config);

  it('generates access token', () => {
    const token = service.generateAccessToken('user-id', 'user@test.com', ['USER']);
    expect(token).toBeDefined();
    const payload = jwtService.decode(token) as { sub: string };
    expect(payload.sub).toBe('user-id');
  });

  it('generates unique refresh tokens', () => {
    const t1 = service.generateRefreshToken();
    const t2 = service.generateRefreshToken();
    expect(t1).not.toBe(t2);
    expect(service.hashRefreshToken(t1)).toBe(service.hashRefreshToken(t1));
    expect(service.hashRefreshToken(t1)).not.toBe(service.hashRefreshToken(t2));
  });
});
