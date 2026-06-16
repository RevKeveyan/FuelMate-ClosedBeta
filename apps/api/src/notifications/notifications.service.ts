import { Injectable, Logger } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { PrismaService } from '../prisma/prisma.module';
import {
  FcmTokenDto,
  NotificationSettingsDto,
  TestNotificationDto,
} from './dto/notification.dto';

@Injectable()
export class NotificationsService {
  private readonly logger = new Logger(NotificationsService.name);

  constructor(
    private readonly prisma: PrismaService,
    private readonly config: ConfigService,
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
    const settings = await this.prisma.notificationSettings.findUnique({ where: { userId } });
    if (settings && !this.isTypeEnabled(settings, type)) {
      return { skipped: true, reason: 'disabled' };
    }

    const devices = await this.prisma.userDevice.findMany({ where: { userId } });
    const fcmKey = this.config.get<string>('FCM_SERVER_KEY');

    for (const device of devices) {
      if (fcmKey) {
        await this.sendFcm(fcmKey, device.fcmToken, title, body, payload);
      } else {
        this.logger.log(`FCM mock: ${device.fcmToken} -> ${title}`);
      }
    }

    const log = await this.prisma.notificationLog.create({
      data: { userId, type, title, body, payload: payload as object },
    });

    return { sent: devices.length, logId: log.id };
  }

  async sendTest(dto: TestNotificationDto) {
    return this.sendToUser(dto.userId, 'test', dto.title, dto.body);
  }

  private isTypeEnabled(
    settings: Record<string, unknown>,
    type: string,
  ): boolean {
    const map: Record<string, string> = {
      price_changed: 'priceChanged',
      price_confirmed: 'priceConfirmed',
      price_rejected: 'priceRejected',
      achievement: 'achievement',
    };
    const key = map[type];
    if (!key) return true;
    return (settings[key] as boolean | undefined) !== false;
  }

  private async sendFcm(
    serverKey: string,
    token: string,
    title: string,
    body: string,
    data?: object,
  ) {
    try {
      await fetch('https://fcm.googleapis.com/fcm/send', {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
          Authorization: `key=${serverKey}`,
        },
        body: JSON.stringify({
          to: token,
          notification: { title, body },
          data,
        }),
      });
    } catch (err) {
      this.logger.error(`FCM send failed: ${err}`);
    }
  }
}
