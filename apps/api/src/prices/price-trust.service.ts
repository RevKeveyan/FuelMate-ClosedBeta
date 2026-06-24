import { Injectable } from '@nestjs/common';
import { PriceStatus, Prisma } from '@prisma/client';
import { PrismaService } from '../prisma/prisma.module';

export interface PriceDecisionInput {
  price: number;
  previousPrice: number | null;
  areaAverage: number | null;
  trustScore: number;
  hasPhoto: boolean;
  recentRejections: number;
}

export interface PriceDecision {
  status: PriceStatus;
  reason: string;
}

export const DEFAULT_PRICE_FRESHNESS_HOURS = 8;

@Injectable()
export class PriceTrustService {
  getFreshnessHours(): number {
    const fromEnv = Number(process.env.PRICE_FRESHNESS_HOURS);
    return Number.isFinite(fromEnv) && fromEnv > 0 ? fromEnv : DEFAULT_PRICE_FRESHNESS_HOURS;
  }

  freshUntil(reportedAt: Date): Date {
    return new Date(reportedAt.getTime() + this.getFreshnessHours() * 60 * 60 * 1000);
  }

  isFresh(reportedAt: Date, now = new Date()): boolean {
    return !this.isExpired(reportedAt, now);
  }
  evaluate(input: PriceDecisionInput): PriceDecision {
    const { price, previousPrice, areaAverage, trustScore, hasPhoto, recentRejections } = input;

    if (recentRejections >= 3) {
      return { status: PriceStatus.PENDING_REVIEW, reason: 'user_has_recent_rejections' };
    }

    const reference = areaAverage ?? previousPrice;
    if (reference != null && reference > 0) {
      const deviation = Math.abs(price - reference) / reference;
      if (deviation > 0.2) {
        return { status: PriceStatus.PENDING_REVIEW, reason: 'deviation_over_20_percent' };
      }
      if (trustScore > 80 && deviation < 0.05) {
        return { status: PriceStatus.PUBLISHED, reason: 'trusted_user_small_deviation' };
      }
    }

    if (trustScore < 20) {
      return { status: PriceStatus.PENDING_REVIEW, reason: 'low_trust_score' };
    }

    if (hasPhoto && trustScore >= 50) {
      return { status: PriceStatus.PUBLISHED, reason: 'photo_and_moderate_trust' };
    }

    if (trustScore >= 70) {
      return { status: PriceStatus.PUBLISHED, reason: 'trusted_user' };
    }

    return { status: PriceStatus.PENDING_REVIEW, reason: 'default_review' };
  }

  isExpired(reportedAt: Date, now = new Date()): boolean {
    const hours = (now.getTime() - reportedAt.getTime()) / (1000 * 60 * 60);
    return hours > this.getFreshnessHours();
  }
}

@Injectable()
export class PricesRepository {
  constructor(private readonly prisma: PrismaService) {}

  async getAreaAverage(stationId: string, fuelTypeId: string): Promise<number | null> {
    const station = await this.prisma.station.findUnique({ where: { id: stationId } });
    if (!station) return null;

    const result = await this.prisma.$queryRaw<{ avg_price: number | null }[]>`
      SELECT AVG(pr.price)::float AS avg_price
      FROM price_reports pr
      INNER JOIN stations s ON s.id = pr.station_id
      WHERE pr.fuel_type_id = ${fuelTypeId}
        AND pr.status IN ('PUBLISHED', 'CONFIRMED')
        AND pr.reported_at > NOW() - INTERVAL '7 days'
        AND ST_DWithin(
          ST_SetSRID(ST_MakePoint(s.longitude, s.latitude), 4326)::geography,
          ST_SetSRID(ST_MakePoint(${station.longitude}, ${station.latitude}), 4326)::geography,
          5000
        )
    `;
    return result[0]?.avg_price ?? null;
  }

  async getPreviousPrice(stationId: string, fuelTypeId: string): Promise<number | null> {
    const prev = await this.prisma.priceReport.findFirst({
      where: {
        stationId,
        fuelTypeId,
        status: { in: [PriceStatus.PUBLISHED, PriceStatus.CONFIRMED] },
      },
      orderBy: { reportedAt: 'desc' },
    });
    return prev ? Number(prev.price) : null;
  }

  async getRecentRejections(userId: string): Promise<number> {
    return this.prisma.priceReport.count({
      where: {
        userId,
        status: PriceStatus.REJECTED,
        reportedAt: { gte: new Date(Date.now() - 30 * 24 * 60 * 60 * 1000) },
      },
    });
  }
}
