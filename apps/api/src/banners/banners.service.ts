import { Injectable } from '@nestjs/common';
import { BannerType } from '@prisma/client';
import { PrismaService } from '../prisma/prisma.module';
import { FavoritesService } from '../favorites/favorites.service';

export interface BannerPayload {
  type: BannerType;
  title: string;
  message: string;
  data?: Record<string, unknown>;
}

@Injectable()
export class BannersService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly favorites: FavoritesService,
  ) {}

  async getHomeBanners(userId: string, lat?: number, lng?: number): Promise<BannerPayload[]> {
    const settings = await this.prisma.userBannerSettings.findUnique({ where: { userId } });
    if (settings && !settings.usefulBanners) return [];

    const banners: BannerPayload[] = [];

    if (settings?.bestPriceBanners !== false && lat != null && lng != null) {
      const best = await this.findBestPriceNearby(lat, lng);
      if (best) {
        banners.push({
          type: BannerType.BEST_PRICE_NEARBY,
          title: 'Best price nearby',
          message: `${best.stationName}: ${best.price} AMD`,
          data: best,
        });
      }
    }

    if (settings?.savingsBanners !== false) {
      banners.push({
        type: BannerType.SAVING_OPPORTUNITY,
        title: 'Savings opportunity',
        message: 'Compare stations before refueling',
      });
    }

    return banners;
  }

  async getProfileBanners(userId: string): Promise<BannerPayload[]> {
    const settings = await this.prisma.userBannerSettings.findUnique({ where: { userId } });
    if (settings && !settings.achievementBanners) return [];

    const recentAchievement = await this.prisma.userAchievement.findFirst({
      where: { userId },
      orderBy: { unlockedAt: 'desc' },
      include: { achievement: true },
    });

    if (recentAchievement) {
      return [{
        type: BannerType.ACHIEVEMENT_UNLOCKED,
        title: recentAchievement.achievement.titleEn,
        message: recentAchievement.achievement.descriptionEn,
        data: { achievementId: recentAchievement.achievementId },
      }];
    }

    const trust = await this.prisma.userTrustScore.findUnique({ where: { userId } });
    if (trust) {
      return [{
        type: BannerType.ACHIEVEMENT_UNLOCKED,
        title: 'Trust score',
        message: `Your trust score: ${trust.score}`,
        data: { score: trust.score },
      }];
    }

    return [];
  }

  async updateSettings(userId: string, data: Partial<Record<string, boolean>>) {
    return this.prisma.userBannerSettings.upsert({
      where: { userId },
      update: data,
      create: { userId, ...data },
    });
  }

  private async findBestPriceNearby(lat: number, lng: number) {
    const rows = await this.prisma.$queryRaw<
      { station_name: string; price: number; station_id: string }[]
    >`
      SELECT s.name AS station_name, pr.price::float AS price, s.id AS station_id
      FROM price_reports pr
      INNER JOIN stations s ON s.id = pr.station_id
      WHERE pr.status IN ('PUBLISHED', 'CONFIRMED')
        AND ST_DWithin(
          ST_SetSRID(ST_MakePoint(s.longitude, s.latitude), 4326)::geography,
          ST_SetSRID(ST_MakePoint(${lng}, ${lat}), 4326)::geography,
          5000
        )
      ORDER BY pr.price ASC
      LIMIT 1
    `;
    const row = rows[0];
    if (!row) return null;
    return { stationName: row.station_name, price: row.price, stationId: row.station_id };
  }
}
