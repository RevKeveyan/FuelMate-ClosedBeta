import { Body, Controller, Get, Post } from '@nestjs/common';
import { ApiBearerAuth, ApiTags } from '@nestjs/swagger';
import { RoleName } from '@prisma/client';
import { Public, Roles } from '../common/decorators/roles.decorator';
import { CurrentUser, AuthUserPayload } from '../common/decorators/current-user.decorator';
import { AnalyticsService } from './analytics.service';
import { TrackEventDto } from './dto/analytics.dto';

@ApiTags('analytics')
@Controller('analytics')
export class AnalyticsController {
  constructor(private readonly analyticsService: AnalyticsService) {}

  @ApiBearerAuth()
  @Post('events')
  track(@CurrentUser() user: AuthUserPayload, @Body() dto: TrackEventDto) {
    return this.analyticsService.track(user.sub, dto.type, dto.payload);
  }

  @Public()
  @Post('events/anonymous')
  trackAnonymous(@Body() dto: TrackEventDto) {
    return this.analyticsService.track(undefined, dto.type, dto.payload);
  }

}
