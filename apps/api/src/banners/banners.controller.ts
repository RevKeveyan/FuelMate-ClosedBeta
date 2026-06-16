import { Body, Controller, Get, Patch, Query } from '@nestjs/common';
import { ApiBearerAuth, ApiTags } from '@nestjs/swagger';
import { Type } from 'class-transformer';
import { IsBoolean, IsNumber, IsOptional } from 'class-validator';
import { RoleName } from '@prisma/client';
import { Roles } from '../common/decorators/roles.decorator';
import { CurrentUser, AuthUserPayload } from '../common/decorators/current-user.decorator';
import { BannersService } from './banners.service';

class BannerSettingsDto {
  @IsOptional() @IsBoolean() usefulBanners?: boolean;
  @IsOptional() @IsBoolean() bestPriceBanners?: boolean;
  @IsOptional() @IsBoolean() savingsBanners?: boolean;
  @IsOptional() @IsBoolean() achievementBanners?: boolean;
  @IsOptional() @IsBoolean() partnerBanners?: boolean;
  @IsOptional() @IsBoolean() pushNotifications?: boolean;
  @IsOptional() @IsBoolean() personalRecommendations?: boolean;
}

class BannerLocationQuery {
  @IsOptional() @Type(() => Number) @IsNumber() lat?: number;
  @IsOptional() @Type(() => Number) @IsNumber() lng?: number;
}

@ApiTags('banners')
@ApiBearerAuth()
@Roles(RoleName.USER, RoleName.MODERATOR, RoleName.ADMIN)
@Controller('banners')
export class BannersController {
  constructor(private readonly bannersService: BannersService) {}

  @Get('home')
  getHome(@CurrentUser() user: AuthUserPayload, @Query() query: BannerLocationQuery) {
    return this.bannersService.getHomeBanners(user.sub, query.lat, query.lng);
  }

  @Get('profile')
  getProfile(@CurrentUser() user: AuthUserPayload) {
    return this.bannersService.getProfileBanners(user.sub);
  }

  @Patch('settings')
  updateSettings(@CurrentUser() user: AuthUserPayload, @Body() dto: BannerSettingsDto) {
    return this.bannersService.updateSettings(user.sub, { ...dto });
  }
}
