import { Injectable } from '@nestjs/common';
import { PrismaService } from '../prisma/prisma.module';
import {
  FcmTokenDto,
  NotificationSettingsDto,
  TestNotificationDto,
} from './dto/notification.dto';
import { NotificationsQueueService } from './notifications-queue.service';

@Injectable()
export class NotificationsService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly queue: NotificationsQueueService,
  ) {}

  async saveFcmToken(userId: string, dto: FcmTokenDto) {
    return this.prisma.userDevice.upsert({
      where: { userId_fcmToken: { userId, fcmToken: dto.fcmToken } },
      update: { platform: dto.platform },
      create: { userId, fcmToken: dto.fcmToken, platform: dto.platform },
    });
  }

  async updateSettings(userId: string, dto: NotificationSettingsDto) {
    return this.prisma.notificationSettings.upsert({
      where: { userId },
      update: dto,
      create: { userId, ...dto },
    });
  }

  async sendToUser(userId: string, type: string, title: string, body: string, payload?: object) {
    return this.queue.enqueue({ userId, type, title, body, payload });
  }

  async sendTest(dto: TestNotificationDto) {
    return this.sendToUser(dto.userId, 'test', dto.title, dto.body);
  }
}
