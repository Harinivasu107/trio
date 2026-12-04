import { Body, Controller, Get, Post, Req, UseGuards } from '@nestjs/common';
import { IsOptional, IsString } from 'class-validator';
import { JwtAuthGuard } from '../auth/jwt-auth.guard';
import { StoriesService } from './stories.service';

class CreateStoryDto {
  @IsString() mediaUrl: string;
  @IsOptional() @IsString() caption?: string;
}

@UseGuards(JwtAuthGuard)
@Controller('stories')
export class StoriesController {
  constructor(private svc: StoriesService) {}
  @Get() list() { return this.svc.active(); }
  @Post() create(@Req() req: any, @Body() dto: CreateStoryDto) { return this.svc.create(req.user.id, dto.mediaUrl, dto.caption); }
}
