import { Body, Controller, Get, Param, Post, Query } from '@nestjs/common';
import { ApiBearerAuth, ApiTags } from '@nestjs/swagger';
import { RoleName } from '@prisma/client';
import { CurrentUser, AuthUserPayload } from '../common/decorators/current-user.decorator';
import { Roles } from '../common/decorators/roles.decorator';
import { PricesService } from './prices.service';
import { SubmitPriceDto } from './dto/price.dto';

@ApiTags('prices')
@ApiBearerAuth()
@Controller()
export class PricesController {
  constructor(private readonly pricesService: PricesService) {}

  @Roles(RoleName.USER, RoleName.MODERATOR, RoleName.ADMIN)
  @Post('stations/:id/prices')
  submit(
    @Param('id') stationId: string,
    @CurrentUser() user: AuthUserPayload,
    @Body() dto: SubmitPriceDto,
  ) {
    return this.pricesService.submit(stationId, user.sub, dto);
  }

  @Roles(RoleName.USER, RoleName.MODERATOR, RoleName.ADMIN)
  @Post('prices/:id/confirm')
  confirm(@Param('id') id: string, @CurrentUser() user: AuthUserPayload) {
    return this.pricesService.confirm(id, user.sub);
  }

  @Get('stations/:id/prices/current')
  getCurrent(@Param('id') stationId: string) {
    return this.pricesService.getCurrentForStation(stationId);
  }

  @Get('prices/history')
  getHistory(
    @Query('stationId') stationId?: string,
    @Query('fuelTypeId') fuelTypeId?: string,
  ) {
    return this.pricesService.getHistory(stationId, fuelTypeId);
  }
}
