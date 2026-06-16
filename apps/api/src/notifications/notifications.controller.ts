import { Body, Controller, Patch, Post } from '@nestjs/common';
import { ApiBearerAuth, ApiTags } from '@nestjs/swagger';
import { RoleName } from '@prisma/client';
import { Roles } from '../common/decorators/roles.decorator';
import { CurrentUser, AuthUserPayload } from '../common/decorators/current-user.decorator';
import { NotificationsService } from './notifications.service';
import {
  FcmTokenDto,
  NotificationSettingsDto,
  TestNotificationDto,
} from './dto/notification.dto';

@ApiTags('notifications')
@Controller()
export class NotificationsController {
  constructor(private readonly notificationsService: NotificationsService) {}

  @ApiBearerAuth()
  @Roles(RoleName.USER, RoleName.MODERATOR, RoleName.ADMIN)
  @Post('devices/fcm-token')
  saveToken(@CurrentUser() user: AuthUserPayload, @Body() dto: FcmTokenDto) {
    return this.notificationsService.saveFcmToken(user.sub, dto);
  }

  @ApiBearerAuth()
  @Roles(RoleName.USER, RoleName.MODERATOR, RoleName.ADMIN)
  @Patch('notification-settings')
  updateSettings(@CurrentUser() user: AuthUserPayload, @Body() dto: NotificationSettingsDto) {
    return this.notificationsService.updateSettings(user.sub, dto);
  }

  @ApiBearerAuth()
  @Roles(RoleName.ADMIN)
  @Post('admin/notifications/test')
  sendTest(@Body() dto: TestNotificationDto) {
    return this.notificationsService.sendTest(dto);
  }
}
