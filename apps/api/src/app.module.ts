import { Module } from '@nestjs/common';
import { ConfigModule } from '@nestjs/config';
import { ThrottlerModule } from '@nestjs/throttler';
import { LoggerModule } from 'nestjs-pino';
import { AuditModule } from './common/audit.module';
import { PrismaModule } from './prisma/prisma.module';
import { RedisModule } from './redis/redis.module';
import { HealthModule } from './health/health.module';
import { AuthModule } from './auth/auth.module';
import { UsersModule } from './users/users.module';
import { FuelTypesModule } from './fuel-types/fuel-types.module';
import { StationsModule } from './stations/stations.module';
import { PricesModule } from './prices/prices.module';
import { ModerationModule } from './moderation/moderation.module';
import { ReviewsModule } from './reviews/reviews.module';
import { FavoritesModule } from './favorites/favorites.module';
import { CarsModule } from './cars/cars.module';
import { FuelJournalModule } from './fuel-journal/fuel-journal.module';
import { StatisticsModule } from './statistics/statistics.module';
import { BannersModule } from './banners/banners.module';
import { AchievementsModule } from './achievements/achievements.module';
import { NotificationsModule } from './notifications/notifications.module';
import { AnalyticsModule } from './analytics/analytics.module';
import { AdminModule } from './admin/admin.module';
import { ActivityModule } from './activity/activity.module';

@Module({
  imports: [
    ConfigModule.forRoot({ isGlobal: true }),
    LoggerModule.forRoot({
      pinoHttp: {
        transport:
          process.env.NODE_ENV !== 'production'
            ? { target: 'pino-pretty', options: { singleLine: true } }
            : undefined,
      },
    }),
    ThrottlerModule.forRoot([{ ttl: 60000, limit: 100 }]),
    AuditModule,
    PrismaModule,
    RedisModule,
    HealthModule,
    AuthModule,
    UsersModule,
    FuelTypesModule,
    StationsModule,
    PricesModule,
    ModerationModule,
    ReviewsModule,
    FavoritesModule,
    CarsModule,
    FuelJournalModule,
    StatisticsModule,
    BannersModule,
    AchievementsModule,
    NotificationsModule,
    AnalyticsModule,
    AdminModule,
    ActivityModule,
  ],
})
export class AppModule {}
