import { Module } from '@nestjs/common';
import { AuthModule } from '../auth/auth.module.js';
import { PrismaModule } from '../../infrastructure/prisma/prisma.module.js';
import { AiProxyController } from './ai-proxy.controller.js';
import { AiProxyService } from './ai-proxy.service.js';

@Module({
  imports: [AuthModule, PrismaModule],
  controllers: [AiProxyController],
  providers: [AiProxyService],
})
export class AiProxyModule {}
