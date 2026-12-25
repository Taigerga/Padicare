import { Injectable, NotFoundException } from '@nestjs/common';
import { PrismaService } from '../../infrastructure/prisma/prisma.service.js';
import { CreateModelReleaseDto } from './dto/create-model-release.dto.js';

@Injectable()
export class ModelReleasesService {
  constructor(private readonly prisma: PrismaService) {}

  create(dto: CreateModelReleaseDto) {
    return this.prisma.modelRelease.create({
      data: {
        version: dto.version,
        ptePath: dto.ptePath,
        sha256: dto.sha256,
        sizeBytes: dto.sizeBytes,
        backend: dto.backend,
        inputShapeJson: dto.inputShapeJson,
        metadataJson: dto.metadataJson,
        isActive: dto.isActive ?? false,
        releaseNotes: dto.releaseNotes,
        minAppVersion: dto.minAppVersion,
      },
    });
  }

  async findLatest() {
    const item = await this.prisma.modelRelease.findFirst({ where: { isActive: true }, orderBy: { createdAt: 'desc' } });
    if (!item) throw new NotFoundException('Belum ada model release aktif');
    return item;
  }

  async findByVersion(version: string) {
    const item = await this.prisma.modelRelease.findUnique({ where: { version } });
    if (!item) throw new NotFoundException('Model release tidak ditemukan');
    return item;
  }

  list() {
    return this.prisma.modelRelease.findMany({ orderBy: { createdAt: 'desc' } });
  }
}
