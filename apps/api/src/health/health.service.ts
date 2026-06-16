import { Injectable } from '@nestjs/common';
import { PrismaService } from '../prisma/prisma.module';
import { RedisService } from '../redis/redis.module';

@Injectable()
export class HealthService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly redis: RedisService,
  ) {}

  async check() {
    let database: 'connected' | 'disconnected' = 'disconnected';
    let redis: 'connected' | 'disconnected' = 'disconnected';

    try {
      await this.prisma.$queryRaw`SELECT 1`;
      database = 'connected';
    } catch {
      database = 'disconnected';
    }

    try {
      const pong = await this.redis.ping();
      redis = pong === 'PONG' ? 'connected' : 'disconnected';
    } catch {
      redis = 'disconnected';
    }

    const status = database === 'connected' && redis === 'connected' ? 'ok' : 'degraded';

    return { status, database, redis };
  }
}
