import { Controller, Delete, Get, Param, Post } from '@nestjs/common';
import { ApiBearerAuth, ApiTags } from '@nestjs/swagger';
import { RoleName } from '@prisma/client';
import { Roles } from '../common/decorators/roles.decorator';
import { CurrentUser, AuthUserPayload } from '../common/decorators/current-user.decorator';
import { FavoritesService } from './favorites.service';

@ApiTags('favorites')
@ApiBearerAuth()
@Roles(RoleName.USER, RoleName.MODERATOR, RoleName.ADMIN)
@Controller('favorites/stations')
export class FavoritesController {
  constructor(private readonly favoritesService: FavoritesService) {}

  @Get()
  list(@CurrentUser() user: AuthUserPayload) {
    return this.favoritesService.list(user.sub);
  }

  @Post(':id')
  add(@Param('id') stationId: string, @CurrentUser() user: AuthUserPayload) {
    return this.favoritesService.add(user.sub, stationId);
  }

  @Delete(':id')
  remove(@Param('id') stationId: string, @CurrentUser() user: AuthUserPayload) {
    return this.favoritesService.remove(user.sub, stationId);
  }
}
