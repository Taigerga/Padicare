import { Global, Module } from '@nestjs/common';
import { ConfigModule, ConfigService } from '@nestjs/config';
import { validateEnv } from '../../config/env.validation.js';
import { PrismaService } from './prisma.service.js';

@Global()
@Module({
  imports: [ConfigModule],
  providers: [
    {
      provide: 'APP_ENV',
      inject: [ConfigService],
      useFactory: () => validateEnv(),
    },
    PrismaService,
  ],
  exports: ['APP_ENV', PrismaService],
})
export class PrismaModule {}

