process.env.DATABASE_URL = process.env.DATABASE_URL ?? 'mysql://root:@localhost:3306/padicare_test';
import { Test, TestingModule } from '@nestjs/testing';
import { INestApplication, ValidationPipe } from '@nestjs/common';
import request from 'supertest';
import { App } from 'supertest/types';
import { AppModule } from './../src/app.module.js';
import { PrismaService } from './../src/infrastructure/prisma/prisma.service.js';

describe('App (e2e)', () => {
  let app: INestApplication<App>;

  beforeEach(async () => {
    const moduleFixture: TestingModule = await Test.createTestingModule({
      imports: [AppModule],
    })
      .overrideProvider(PrismaService)
      .useValue({
        $connect: async () => undefined,
        $disconnect: async () => undefined,
        $queryRawUnsafe: async () => 1,
        modelRelease: { findMany: async () => [], findFirst: async () => null, findUnique: async () => null },
        user: { findUnique: async () => null, findMany: async () => [] },
        aiConversation: { findMany: async () => [], findFirst: async () => null, create: async () => ({}) },
        aiMessage: { findMany: async () => [], create: async () => ({}) },
      })
      .compile();

    app = moduleFixture.createNestApplication();
    app.setGlobalPrefix('api/v1');
    app.useGlobalPipes(new ValidationPipe({ whitelist: true, forbidNonWhitelisted: true, transform: true }));
    await app.init();
  });

  it('/api/v1/health (GET)', async () => {
    const res = await request(app.getHttpServer()).get('/api/v1/health').expect(200);
    expect(res.body.success).toBe(true);
    expect(res.body.data.service).toBe('padicare-backend');
  });

  it('/api/v1/ai/status (GET)', async () => {
    const res = await request(app.getHttpServer()).get('/api/v1/ai/status').expect(200);
    expect(res.body.success).toBe(true);
    expect(res.body.data.enabled).toBe(false);
  });

  it('/api/v1/model-releases (GET)', async () => {
    const res = await request(app.getHttpServer()).get('/api/v1/model-releases').expect(200);
    expect(res.body.success).toBe(true);
    expect(Array.isArray(res.body.data)).toBe(true);
  });

  it('/api/v1/ai/chat (POST) menolak tanpa auth', async () => {
    await request(app.getHttpServer())
      .post('/api/v1/ai/chat')
      .send({ message: 'Halo', consent: true })
      .expect(401);
  });

  it('/api/v1/ai/conversations (GET) menolak tanpa auth', async () => {
    await request(app.getHttpServer()).get('/api/v1/ai/conversations').expect(401);
  });

  afterEach(async () => {
    await app.close();
  });
});
