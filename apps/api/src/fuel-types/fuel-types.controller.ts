import { Body, Controller, Delete, Get, Param, Patch, Post } from '@nestjs/common';
import { ApiBearerAuth, ApiTags } from '@nestjs/swagger';
import { RoleName } from '@prisma/client';
import { Public, Roles } from '../common/decorators/roles.decorator';
import { CurrentUser, AuthUserPayload } from '../common/decorators/current-user.decorator';
import { FuelTypesService } from './fuel-types.service';
import { CreateFuelTypeDto, UpdateFuelTypeDto } from './dto/fuel-type.dto';

@ApiTags('fuel-types')
@Controller()
export class FuelTypesController {
  constructor(private readonly fuelTypesService: FuelTypesService) {}

  @Public()
  @Get('fuel-types')
  findAll() {
    return this.fuelTypesService.findAll();
  }

  @ApiBearerAuth()
  @Roles(RoleName.ADMIN)
  @Post('admin/fuel-types')
  create(@Body() dto: CreateFuelTypeDto, @CurrentUser() user: AuthUserPayload) {
    return this.fuelTypesService.create(dto, user.sub);
  }

  @ApiBearerAuth()
  @Roles(RoleName.ADMIN)
  @Patch('admin/fuel-types/:id')
  update(
    @Param('id') id: string,
    @Body() dto: UpdateFuelTypeDto,
    @CurrentUser() user: AuthUserPayload,
  ) {
    return this.fuelTypesService.update(id, dto, user.sub);
  }

  @ApiBearerAuth()
  @Roles(RoleName.ADMIN)
  @Delete('admin/fuel-types/:id')
  remove(@Param('id') id: string, @CurrentUser() user: AuthUserPayload) {
    return this.fuelTypesService.remove(id, user.sub);
  }
}
