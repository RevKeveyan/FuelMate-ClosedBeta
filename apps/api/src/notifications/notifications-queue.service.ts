import { Injectable, Logger, OnModuleDestroy, OnModuleInit } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { Queue, Worker } from 'bullmq';
import { NotificationsDeliveryService } from './notifications-delivery.service';

export interface NotificationJobData {
  userId: string;
  type: string;
  title: string;
  body: string;
  payload?: object;
}

@Injectable()
export class NotificationsQueueService implements OnModuleInit, OnModuleDestroy {
  private readonly logger = new Logger(NotificationsQueueService.name);
  private queue: Queue | null = null;
  private worker: Worker | null = null;

  constructor(
    private readonly delivery: NotificationsDeliveryService,
    private readonly config: ConfigService,
  ) {}

  private getConnectionOptions() {
    const url = this.config.get<string>('REDIS_URL', 'redis://localhost:6379');
    const parsed = new URL(url);
    return {
      host: parsed.hostname,
      port: parseInt(parsed.port || '6379', 10),
      password: parsed.password || undefined,
      maxRetriesPerRequest: null as null,
    };
  }

  async onModuleInit() {
    if (this.config.get<string>('DISABLE_BULLMQ') === 'true') return;
    try {
      const connection = this.getConnectionOptions();
      this.queue = new Queue('notifications', { connection });
      this.worker = new Worker(
        'notifications',
        async (job) => {
          const { userId, type, title, body, payload } = job.data as NotificationJobData;
          return this.delivery.deliverToUser(userId, type, title, body, payload);
        },
        { connection },
      );
      this.worker.on('failed', (job, err) => {
        this.logger.error(`Notification job ${job?.id} failed: ${err.message}`);
      });
      this.logger.log('BullMQ notifications queue started');
    } catch (err) {
      this.logger.warn(`BullMQ init failed, using sync delivery: ${err}`);
    }
  }

  async onModuleDestroy() {
    await this.worker?.close();
    await this.queue?.close();
  }

  async enqueue(data: NotificationJobData) {
    if (this.queue) {
      return this.queue.add('send', data, {
        attempts: 3,
        backoff: { type: 'exponential', delay: 2000 },
      });
    }
    return this.delivery.deliverToUser(
      data.userId,
      data.type,
      data.title,
      data.body,
      data.payload,
    );
  }
}
