import { Module } from '@nestjs/common';
import { AuthModule } from '../auth/auth.module.js';
import { StorageService } from '../../infrastructure/storage/storage.service.js';
import { StorageController } from './storage.controller.js';

@Module({
  imports: [AuthModule],
  controllers: [StorageController],
  providers: [StorageService],
  exports: [StorageService],
})
export class StorageModule {}
