import { Body, Controller, Delete, Get, Param, Patch, Post, Query } from '@nestjs/common';
import { ApiBearerAuth, ApiTags } from '@nestjs/swagger';
import { RoleName } from '@prisma/client';
import { Roles } from '../common/decorators/roles.decorator';
import { CurrentUser, AuthUserPayload } from '../common/decorators/current-user.decorator';
import { FuelJournalService } from './fuel-journal.service';
import { CreateFuelEntryDto, UpdateFuelEntryDto } from './dto/fuel-entry.dto';

@ApiTags('fuel-journal')
@ApiBearerAuth()
@Roles(RoleName.USER, RoleName.MODERATOR, RoleName.ADMIN)
@Controller('fuel-entries')
export class FuelJournalController {
  constructor(private readonly fuelJournalService: FuelJournalService) {}

  @Get()
  list(@CurrentUser() user: AuthUserPayload, @Query('carId') carId?: string) {
    return this.fuelJournalService.list(user.sub, carId);
  }

  @Get(':id')
  getOne(@CurrentUser() user: AuthUserPayload, @Param('id') id: string) {
    return this.fuelJournalService.getById(user.sub, id);
  }

  @Post()
  create(@CurrentUser() user: AuthUserPayload, @Body() dto: CreateFuelEntryDto) {
    return this.fuelJournalService.create(user.sub, dto);
  }

  @Patch(':id')
  update(
    @CurrentUser() user: AuthUserPayload,
    @Param('id') id: string,
    @Body() dto: UpdateFuelEntryDto,
  ) {
    return this.fuelJournalService.update(user.sub, id, dto);
  }

  @Delete(':id')
  remove(@CurrentUser() user: AuthUserPayload, @Param('id') id: string) {
    return this.fuelJournalService.remove(user.sub, id);
  }
}
