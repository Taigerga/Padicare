import { Module } from '@nestjs/common';
import { APP_GUARD } from '@nestjs/core';
import { ConfigModule } from '@nestjs/config';
import { ThrottlerGuard, ThrottlerModule } from '@nestjs/throttler';
import { validateEnv } from './config/env.validation.js';
import { PrismaModule } from './infrastructure/prisma/prisma.module.js';
import { HealthModule } from './modules/health/health.module.js';
import { AuthModule } from './modules/auth/auth.module.js';
import { UsersModule } from './modules/users/users.module.js';
import { ScansModule } from './modules/scans/scans.module.js';
import { SyncModule } from './modules/sync/sync.module.js';
import { StorageModule } from './modules/storage/storage.module.js';
import { ModelReleasesModule } from './modules/model-releases/model-releases.module.js';
import { AiProxyModule } from './modules/ai-proxy/ai-proxy.module.js';

@Module({
  imports: [
    ConfigModule.forRoot({
      isGlobal: true,
      validate: () => validateEnv() as unknown as Record<string, unknown>,
    }),
    ThrottlerModule.forRoot([{ ttl: 60000, limit: 60 }]),
    PrismaModule,
    HealthModule,
    UsersModule,
    AuthModule,
    ScansModule,
    SyncModule,
    StorageModule,
    ModelReleasesModule,
    AiProxyModule,
  ],
  providers: [
    {
      provide: APP_GUARD,
      useClass: ThrottlerGuard,
    },
  ],
})
export class AppModule {}
