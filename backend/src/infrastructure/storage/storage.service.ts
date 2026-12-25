import { BadRequestException, Injectable } from '@nestjs/common';
import { mkdir, writeFile } from 'node:fs/promises';
import { join } from 'node:path';
import { randomUUID } from 'node:crypto';

function detectImageType(buffer: Buffer): { mime: string; ext: string } | null {
  if (buffer.length >= 3 && buffer[0] === 0xff && buffer[1] === 0xd8 && buffer[2] === 0xff) {
    return { mime: 'image/jpeg', ext: '.jpg' };
  }
  const pngMagic = Buffer.from([0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a]);
  if (buffer.length >= 8 && buffer.subarray(0, 8).equals(pngMagic)) {
    return { mime: 'image/png', ext: '.png' };
  }
  if (
    buffer.length >= 12 &&
    buffer.toString('ascii', 0, 4) === 'RIFF' &&
    buffer.toString('ascii', 8, 12) === 'WEBP'
  ) {
    return { mime: 'image/webp', ext: '.webp' };
  }
  return null;
}

@Injectable()
export class StorageService {
  private readonly root = process.env.STORAGE_LOCAL_PATH ?? './uploads';

  async saveScanImage(file: { originalname: string; buffer: Buffer; mimetype: string }) {
    const detected = detectImageType(file.buffer);
    if (!detected) {
      throw new BadRequestException('Tipe file tidak didukung. Gunakan JPG/PNG/WebP.');
    }
    const dir = join(this.root, 'scans');
    await mkdir(dir, { recursive: true });
    const name = `${Date.now()}-${randomUUID()}${detected.ext}`;
    const full = join(dir, name);
    await writeFile(full, file.buffer);
    return { path: full.replace(/\\/g, '/'), filename: name, mimetype: detected.mime, size: file.buffer.length };
  }
}
