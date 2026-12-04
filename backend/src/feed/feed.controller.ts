import { Body, Controller, Get, Param, ParseUUIDPipe, Post, Req, UseGuards } from '@nestjs/common';
import { IsOptional, IsString } from 'class-validator';
import { JwtAuthGuard } from '../auth/jwt-auth.guard';
import { FeedService } from './feed.service';

class CreatePostDto {
  @IsString() body: string;
  @IsOptional() @IsString() imageUrl?: string;
}

@UseGuards(JwtAuthGuard)
@Controller('posts')
export class FeedController {
  constructor(private feed: FeedService) {}
  @Get() list(@Req() req: any) { return this.feed.list(req.user.id); }
  @Post() create(@Req() req: any, @Body() dto: CreatePostDto) { return this.feed.create(req.user.id, dto.body, dto.imageUrl); }
  @Post(':id/like') like(@Req() req: any, @Param('id', ParseUUIDPipe) id: string) { return this.feed.toggleLike(req.user.id, id); }
}
