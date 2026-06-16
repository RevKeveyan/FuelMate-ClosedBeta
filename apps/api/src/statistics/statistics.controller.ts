import { Controller, Get, Param, Query } from '@nestjs/common';
import { ApiBearerAuth, ApiTags } from '@nestjs/swagger';
import { RoleName } from '@prisma/client';
import { Roles } from '../common/decorators/roles.decorator';
import { CurrentUser, AuthUserPayload } from '../common/decorators/current-user.decorator';
import { StatisticsService } from './statistics.service';

@ApiTags('statistics')
@ApiBearerAuth()
@Roles(RoleName.USER, RoleName.MODERATOR, RoleName.ADMIN)
@Controller('cars/:id/statistics')
export class StatisticsController {
  constructor(private readonly statisticsService: StatisticsService) {}

  @Get()
  getStats(
    @Param('id') carId: string,
    @CurrentUser() user: AuthUserPayload,
    @Query('period') period: 'month' | 'year' = 'month',
  ) {
    return this.statisticsService.getCarStatistics(carId, user.sub, period);
  }

  @Get('chart')
  getChart(
    @Param('id') carId: string,
    @CurrentUser() user: AuthUserPayload,
    @Query('type') type: string,
  ) {
    return this.statisticsService.getChartData(carId, user.sub, type);
  }
}
