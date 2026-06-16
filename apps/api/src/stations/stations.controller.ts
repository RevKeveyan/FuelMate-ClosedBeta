import { Body, Controller, Get, Param, Post, Query } from '@nestjs/common';
import { ApiBearerAuth, ApiTags } from '@nestjs/swagger';
import { RoleName } from '@prisma/client';
import { Public, Roles } from '../common/decorators/roles.decorator';
import { StationsService } from './stations.service';
import { CreateStationDto, StationQueryDto } from './dto/station.dto';

@ApiTags('stations')
@Controller('stations')
export class StationsController {
  constructor(private readonly stationsService: StationsService) {}

  @Public()
  @Get()
  findNearby(@Query() query: StationQueryDto) {
    return this.stationsService.findNearby(query);
  }

  @Public()
  @Get(':id')
  findOne(@Param('id') id: string) {
    return this.stationsService.findById(id);
  }

  @ApiBearerAuth()
  @Roles(RoleName.ADMIN)
  @Post()
  create(@Body() dto: CreateStationDto) {
    return this.stationsService.create(dto);
  }
}
