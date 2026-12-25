import { Module } from '@nestjs/common';
import { AuthModule } from '../auth/auth.module.js';
import { ScansModule } from '../scans/scans.module.js';
import { SyncController } from './sync.controller.js';

@Module({
  imports: [AuthModule, ScansModule],
  controllers: [SyncController],
})
export class SyncModule {}
