import { Controller, Get } from '@nestjs/common';
import { ApiBearerAuth, ApiTags } from '@nestjs/swagger';
import { RoleName } from '@prisma/client';
import { Roles } from '../common/decorators/roles.decorator';
import { PrismaService } from '../prisma/prisma.module';

@ApiTags('admin')
@ApiBearerAuth()
@Roles(RoleName.ADMIN)
@Controller('admin')
export class AdminController {
  constructor(private readonly prisma: PrismaService) {}

  @Get('dashboard')
  async dashboard() {
    const [users, stations, pendingPrices, reviews, fuelEntries] = await Promise.all([
      this.prisma.user.count(),
      this.prisma.station.count(),
      this.prisma.priceReport.count({ where: { status: 'PENDING_REVIEW' } }),
      this.prisma.review.count(),
      this.prisma.fuelEntry.count(),
    ]);

    return { users, stations, pendingPrices, reviews, fuelEntries };
  }

  @Get('users')
  listUsers() {
    return this.prisma.user.findMany({
      include: { roles: { include: { role: true } }, trustScore: true },
      orderBy: { createdAt: 'desc' },
      take: 100,
    });
  }
}
