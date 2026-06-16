import { Controller, Get } from '@nestjs/common';
import { ApiBearerAuth, ApiTags } from '@nestjs/swagger';
import { RoleName } from '@prisma/client';
import { Roles } from '../common/decorators/roles.decorator';
import { CurrentUser, AuthUserPayload } from '../common/decorators/current-user.decorator';
import { ActivityService } from './activity.service';

@ApiTags('activity')
@ApiBearerAuth()
@Roles(RoleName.USER, RoleName.MODERATOR, RoleName.ADMIN)
@Controller('activity')
export class ActivityController {
  constructor(private readonly activityService: ActivityService) {}

  @Get('center')
  getCenter(@CurrentUser() user: AuthUserPayload) {
    return this.activityService.getActivityCenter(user.sub);
  }
}
