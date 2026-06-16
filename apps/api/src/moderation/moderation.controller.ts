import { Body, Controller, Get, Param, Post } from '@nestjs/common';
import { ApiBearerAuth, ApiTags } from '@nestjs/swagger';
import { RoleName } from '@prisma/client';
import { Roles } from '../common/decorators/roles.decorator';
import { CurrentUser, AuthUserPayload } from '../common/decorators/current-user.decorator';
import { ModerationService } from './moderation.service';
import { RejectPriceDto } from './dto/moderation.dto';

@ApiTags('moderation')
@ApiBearerAuth()
@Roles(RoleName.MODERATOR, RoleName.ADMIN)
@Controller('moderation')
export class ModerationController {
  constructor(private readonly moderationService: ModerationService) {}

  @Get('prices')
  listPrices() {
    return this.moderationService.listPendingPrices();
  }

  @Post('prices/:id/approve')
  approve(@Param('id') id: string, @CurrentUser() user: AuthUserPayload) {
    return this.moderationService.approve(id, user.sub);
  }

  @Post('prices/:id/reject')
  reject(
    @Param('id') id: string,
    @CurrentUser() user: AuthUserPayload,
    @Body() dto: RejectPriceDto,
  ) {
    return this.moderationService.reject(id, user.sub, dto);
  }
}
