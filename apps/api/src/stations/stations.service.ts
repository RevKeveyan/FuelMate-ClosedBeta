import { BadRequestException, Injectable, NotFoundException } from '@nestjs/common';
import { Prisma } from '@prisma/client';
import { PrismaService } from '../prisma/prisma.module';
import { CreateStationDto, StationQueryDto } from './dto/station.dto';

interface StationRow {
  id: string;
  name: string;
  address: string;
  latitude: number;
  longitude: number;
  brand_id: string | null;
  brand_name: string | null;
  opening_hours: unknown;
  status: string;
  distance_m: number;
  avg_rating: number | null;
}

@Injectable()
export class StationsService {
  constructor(private readonly prisma: PrismaService) {}

  async findNearby(query: StationQueryDto) {
    const radius = query.radius ?? 5000;
    const brandFilter = query.brand
      ? Prisma.sql`AND b.name ILIKE ${`%${query.brand}%`}`
      : Prisma.empty;
    const ratingFilter =
      query.minRating != null
        ? Prisma.sql`AND COALESCE(r.avg_rating, 0) >= ${query.minRating}`
        : Prisma.empty;

    const rows = await this.prisma.$queryRaw<StationRow[]>`
      SELECT
        s.id,
        s.name,
        s.address,
        s.latitude,
        s.longitude,
        s.brand_id,
        b.name AS brand_name,
        s.opening_hours,
        s.status,
        ST_Distance(
          ST_SetSRID(ST_MakePoint(s.longitude, s.latitude), 4326)::geography,
          ST_SetSRID(ST_MakePoint(${query.lng}, ${query.lat}), 4326)::geography
        ) AS distance_m,
        r.avg_rating
      FROM stations s
      LEFT JOIN brands b ON b.id = s.brand_id
      LEFT JOIN (
        SELECT station_id, AVG(overall)::float AS avg_rating
        FROM reviews
        WHERE is_hidden = false
        GROUP BY station_id
      ) r ON r.station_id = s.id
      WHERE s.status = 'active'
        AND ST_DWithin(
          ST_SetSRID(ST_MakePoint(s.longitude, s.latitude), 4326)::geography,
          ST_SetSRID(ST_MakePoint(${query.lng}, ${query.lat}), 4326)::geography,
          ${radius}
        )
        ${brandFilter}
        ${ratingFilter}
      ORDER BY distance_m ASC
      LIMIT 100
    `;

    if (query.fuelType) {
      const withFuel = await this.prisma.$queryRaw<StationRow[]>`
        SELECT DISTINCT ON (s.id)
          s.id, s.name, s.address, s.latitude, s.longitude,
          s.brand_id, b.name AS brand_name, s.opening_hours, s.status,
          ST_Distance(
            ST_SetSRID(ST_MakePoint(s.longitude, s.latitude), 4326)::geography,
            ST_SetSRID(ST_MakePoint(${query.lng}, ${query.lat}), 4326)::geography
          ) AS distance_m,
          r.avg_rating
        FROM stations s
        INNER JOIN station_fuels sf ON sf.station_id = s.id
        INNER JOIN fuel_types ft ON ft.id = sf.fuel_type_id
        LEFT JOIN brands b ON b.id = s.brand_id
        LEFT JOIN (
          SELECT station_id, AVG(overall)::float AS avg_rating
          FROM reviews WHERE is_hidden = false GROUP BY station_id
        ) r ON r.station_id = s.id
        WHERE s.status = 'active'
          AND ft.code = ${query.fuelType}
          AND ST_DWithin(
            ST_SetSRID(ST_MakePoint(s.longitude, s.latitude), 4326)::geography,
            ST_SetSRID(ST_MakePoint(${query.lng}, ${query.lat}), 4326)::geography,
            ${radius}
          )
        ORDER BY s.id, distance_m ASC
      `;
      return this.enrichStations(withFuel.length ? withFuel : rows);
    }

    return this.enrichStations(rows);
  }

  async findById(id: string) {
    const station = await this.prisma.station.findUnique({
      where: { id },
      include: {
        brand: true,
        fuels: { include: { fuelType: true } },
        reviews: {
          where: { isHidden: false },
          take: 10,
          orderBy: { createdAt: 'desc' },
          include: { user: { select: { id: true, displayName: true, avatarUrl: true } } },
        },
      },
    });
    if (!station) throw new NotFoundException('Station not found');

    const avgRating = await this.prisma.review.aggregate({
      where: { stationId: id, isHidden: false },
      _avg: { overall: true },
      _count: true,
    });

    const currentPrices = await this.getCurrentPricesForStation(id);

    return {
      ...station,
      avgRating: avgRating._avg.overall ?? 0,
      reviewCount: avgRating._count,
      currentPrices,
    };
  }

  async create(dto: CreateStationDto) {
    if (dto.latitude < -90 || dto.latitude > 90 || dto.longitude < -180 || dto.longitude > 180) {
      throw new BadRequestException('Invalid coordinates');
    }

    const station = await this.prisma.station.create({
      data: {
        brandId: dto.brandId,
        name: dto.name,
        address: dto.address,
        latitude: dto.latitude,
        longitude: dto.longitude,
        openingHours: dto.openingHours as Prisma.InputJsonValue,
        fuels: dto.fuelTypeIds?.length
          ? {
              create: dto.fuelTypeIds.map((fuelTypeId) => ({ fuelTypeId })),
            }
          : undefined,
      },
      include: { brand: true, fuels: { include: { fuelType: true } } },
    });

    await this.prisma.$executeRaw`
      UPDATE stations
      SET location = ST_SetSRID(ST_MakePoint(${dto.longitude}, ${dto.latitude}), 4326)::geography
      WHERE id = ${station.id}::uuid
    `.catch(() => undefined);

    return station;
  }

  private async enrichStations(rows: StationRow[]) {
    const ids = rows.map((r) => r.id);
    if (!ids.length) return [];

    const prices = await this.prisma.$queryRaw<
      { station_id: string; fuel_code: string; price: number; status: string; reported_at: Date }[]
    >`
      SELECT DISTINCT ON (pr.station_id, pr.fuel_type_id)
        pr.station_id,
        ft.code AS fuel_code,
        pr.price::float,
        pr.status,
        pr.reported_at
      FROM price_reports pr
      INNER JOIN fuel_types ft ON ft.id = pr.fuel_type_id
      WHERE pr.station_id IN (${Prisma.join(ids)})
        AND pr.status IN ('PUBLISHED', 'CONFIRMED')
      ORDER BY pr.station_id, pr.fuel_type_id, pr.reported_at DESC
    `;

    return rows.map((row) => ({
      id: row.id,
      name: row.name,
      address: row.address,
      latitude: row.latitude,
      longitude: row.longitude,
      brand: row.brand_name,
      openingHours: row.opening_hours,
      distanceM: Math.round(row.distance_m),
      avgRating: row.avg_rating ?? 0,
      prices: prices
        .filter((p) => p.station_id === row.id)
        .map((p) => ({
          fuelCode: p.fuel_code,
          price: p.price,
          status: p.status,
          reportedAt: p.reported_at,
        })),
    }));
  }

  private async getCurrentPricesForStation(stationId: string) {
    const reports = await this.prisma.priceReport.findMany({
      where: {
        stationId,
        status: { in: ['PUBLISHED', 'CONFIRMED', 'PENDING_REVIEW'] },
      },
      orderBy: { reportedAt: 'desc' },
      include: {
        fuelType: true,
        user: { select: { id: true, displayName: true } },
        confirmations: true,
      },
    });

    const latestByFuel = new Map<string, typeof reports[0]>();
    for (const report of reports) {
      if (!latestByFuel.has(report.fuelTypeId)) {
        latestByFuel.set(report.fuelTypeId, report);
      }
    }

    return Array.from(latestByFuel.values()).map((r) => ({
      id: r.id,
      fuelType: r.fuelType,
      price: Number(r.price),
      status: r.status,
      reportedAt: r.reportedAt,
      author: r.user,
      confirmationsCount: r.confirmations.length,
      trustStatus: this.mapTrustStatus(r.status),
    }));
  }

  private mapTrustStatus(status: string): string {
    switch (status) {
      case 'CONFIRMED':
        return 'verified';
      case 'PUBLISHED':
        return 'likely';
      case 'PENDING_REVIEW':
        return 'pending';
      case 'REJECTED':
        return 'rejected';
      case 'EXPIRED':
        return 'stale';
      default:
        return 'unknown';
    }
  }
}
