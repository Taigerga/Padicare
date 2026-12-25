import { Injectable, NotFoundException } from '@nestjs/common';
import { PrismaService } from '../../infrastructure/prisma/prisma.service.js';
import { CreateScanDto } from './dto/create-scan.dto.js';
import { ListScansDto } from './dto/list-scans.dto.js';

@Injectable()
export class ScansService {
  constructor(private readonly prisma: PrismaService) {}

  async create(userId: string, dto: CreateScanDto) {
    return this.prisma.scan.upsert({
      where: { userId_clientScanId: { userId, clientScanId: dto.clientScanId } },
      update: {
        imagePath: dto.imagePath,
        source: dto.source,
        top1Index: dto.top1Index,
        top1Id: dto.top1Id,
        top1NameId: dto.top1NameId,
        top1NameEn: dto.top1NameEn,
        confidence: dto.confidence,
        energy: dto.energy,
        status: dto.status,
        top3Json: dto.top3Json,
        modelVersion: dto.modelVersion,
        backend: dto.backend,
        inferenceMs: dto.inferenceMs,
        preprocessMs: dto.preprocessMs,
        totalMs: dto.totalMs,
        sourceWidth: dto.sourceWidth,
        sourceHeight: dto.sourceHeight,
        consentUpload: dto.consentUpload ?? false,
        scannedAt: new Date(dto.scannedAt),
        deletedAt: null,
        syncStatus: 'synced',
      },
      create: {
        userId,
        clientScanId: dto.clientScanId,
        imagePath: dto.imagePath,
        source: dto.source,
        top1Index: dto.top1Index,
        top1Id: dto.top1Id,
        top1NameId: dto.top1NameId,
        top1NameEn: dto.top1NameEn,
        confidence: dto.confidence,
        energy: dto.energy,
        status: dto.status,
        top3Json: dto.top3Json,
        modelVersion: dto.modelVersion,
        backend: dto.backend,
        inferenceMs: dto.inferenceMs,
        preprocessMs: dto.preprocessMs,
        totalMs: dto.totalMs,
        sourceWidth: dto.sourceWidth,
        sourceHeight: dto.sourceHeight,
        consentUpload: dto.consentUpload ?? false,
        scannedAt: new Date(dto.scannedAt),
        syncStatus: 'synced',
      },
    });
  }

  async list(userId: string, query: ListScansDto) {
    const page = query.page ?? 1;
    const limit = query.limit ?? 20;
    const where = { userId, deletedAt: null, ...(query.status ? { status: query.status } : {}) };
    const [items, total] = await this.prisma.$transaction([
      this.prisma.scan.findMany({ where, orderBy: { scannedAt: 'desc' }, skip: (page - 1) * limit, take: limit }),
      this.prisma.scan.count({ where }),
    ]);
    return { items, meta: { page, limit, total } };
  }

  async findOne(userId: string, id: string) {
    const item = await this.prisma.scan.findFirst({ where: { id, userId, deletedAt: null } });
    if (!item) throw new NotFoundException('Scan tidak ditemukan');
    return item;
  }

  async remove(userId: string, id: string) {
    await this.findOne(userId, id);
    await this.prisma.scan.update({ where: { id }, data: { deletedAt: new Date(), syncStatus: 'synced' } });
    return { deleted: true };
  }
}
