import { Body, Controller, Delete, Get, Param, Patch, Post } from '@nestjs/common';
import { ApiBearerAuth, ApiTags } from '@nestjs/swagger';
import { RoleName } from '@prisma/client';
import { Roles } from '../common/decorators/roles.decorator';
import { CurrentUser, AuthUserPayload } from '../common/decorators/current-user.decorator';
import { CarsService } from './cars.service';
import { CreateCarDto, UpdateCarDto } from './dto/car.dto';

@ApiTags('cars')
@ApiBearerAuth()
@Roles(RoleName.USER, RoleName.MODERATOR, RoleName.ADMIN)
@Controller('cars')
export class CarsController {
  constructor(private readonly carsService: CarsService) {}

  @Get()
  list(@CurrentUser() user: AuthUserPayload) {
    return this.carsService.list(user.sub);
  }

  @Post()
  create(@CurrentUser() user: AuthUserPayload, @Body() dto: CreateCarDto) {
    return this.carsService.create(user.sub, dto);
  }

  @Patch(':id')
  update(
    @CurrentUser() user: AuthUserPayload,
    @Param('id') id: string,
    @Body() dto: UpdateCarDto,
  ) {
    return this.carsService.update(user.sub, id, dto);
  }

  @Delete(':id')
  remove(@CurrentUser() user: AuthUserPayload, @Param('id') id: string) {
    return this.carsService.remove(user.sub, id);
  }

  @Post(':id/set-active')
  setActive(@CurrentUser() user: AuthUserPayload, @Param('id') id: string) {
    return this.carsService.setActive(user.sub, id);
  }
}
