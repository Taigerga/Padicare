import { Body, Controller, Get, Param, Post, UseGuards } from '@nestjs/common';
import { JwtAccessGuard } from '../../common/guards/jwt-access.guard.js';
import { Roles } from '../../common/decorators/roles.decorator.js';
import { RolesGuard } from '../../common/guards/roles.guard.js';
import { ModelReleasesService } from './model-releases.service.js';
import { CreateModelReleaseDto } from './dto/create-model-release.dto.js';

@Controller('model-releases')
export class ModelReleasesController {
  constructor(private readonly service: ModelReleasesService) {}

  @Get('latest')
  async latest() {
    return { success: true, data: await this.service.findLatest() };
  }

  @Get()
  async list() {
    return { success: true, data: await this.service.list() };
  }

  @Get(':version')
  async byVersion(@Param('version') version: string) {
    return { success: true, data: await this.service.findByVersion(version) };
  }

  @UseGuards(JwtAccessGuard, RolesGuard)
  @Roles('ADMIN')
  @Post()
  async create(@Body() dto: CreateModelReleaseDto) {
    return { success: true, data: await this.service.create(dto) };
  }
}
