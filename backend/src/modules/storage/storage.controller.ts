import { BadRequestException, Controller, Post, UploadedFile, UseGuards, UseInterceptors } from '@nestjs/common';
import { FileInterceptor } from '@nestjs/platform-express';
import { JwtAccessGuard } from '../../common/guards/jwt-access.guard.js';
import { StorageService } from '../../infrastructure/storage/storage.service.js';

@Controller('storage')
@UseGuards(JwtAccessGuard)
export class StorageController {
  constructor(private readonly storage: StorageService) {}

  @Post('scans/image')
  @UseInterceptors(FileInterceptor('file', { limits: { fileSize: 5 * 1024 * 1024 } }))
  async uploadScanImage(@UploadedFile() file: any) {
    if (!file) throw new BadRequestException('File gambar wajib diisi (field: file)');
    const data = await this.storage.saveScanImage(file);
    return { success: true, data };
  }
}
