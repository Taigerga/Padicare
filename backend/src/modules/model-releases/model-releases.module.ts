import { Module } from '@nestjs/common';
import { AuthModule } from '../auth/auth.module.js';
import { ModelReleasesController } from './model-releases.controller.js';
import { ModelReleasesService } from './model-releases.service.js';

@Module({
  imports: [AuthModule],
  controllers: [ModelReleasesController],
  providers: [ModelReleasesService],
})
export class ModelReleasesModule {}
