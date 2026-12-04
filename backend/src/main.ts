import 'dotenv/config';
import 'reflect-metadata';
import { NestFactory } from '@nestjs/core';
import { NestExpressApplication } from '@nestjs/platform-express';
import { ValidationPipe } from '@nestjs/common';
import { AppModule } from './app.module';
import { UPLOAD_DIR } from './uploads/uploads.constants';

async function bootstrap() {
  const app = await NestFactory.create<NestExpressApplication>(AppModule);
  app.enableCors();
  app.useGlobalPipes(new ValidationPipe({ whitelist: true }));
  // Dev storage on local disk. In production use S3 or similar (host disks are often temporary).
  app.useStaticAssets(UPLOAD_DIR, { prefix: '/files' });
  await app.listen(process.env.PORT || 3000, '0.0.0.0');
}
bootstrap();
