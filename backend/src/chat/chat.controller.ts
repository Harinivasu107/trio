import { Body, Controller, Get, Param, ParseUUIDPipe, Post, Query, Req, UseGuards } from '@nestjs/common';
import { ArrayMaxSize, IsArray, IsOptional, IsString, IsUUID } from 'class-validator';
import { JwtAuthGuard } from '../auth/jwt-auth.guard';
import { ChatGateway } from './chat.gateway';
import { ChatService } from './chat.service';

class CreateConversationDto {
  @IsArray() @ArrayMaxSize(256) @IsUUID('all', { each: true }) memberIds: string[];
  @IsOptional() @IsString() title?: string;
}

@UseGuards(JwtAuthGuard)
@Controller('conversations')
export class ChatController {
  constructor(private chat: ChatService, private gateway: ChatGateway) {}

  @Get() list(@Req() req: any) { return this.chat.list(req.user.id); }

  @Post()
  async create(@Req() req: any, @Body() dto: CreateConversationDto) {
    const conv = await this.chat.create(req.user.id, dto.memberIds, dto.title);
    this.gateway.announceConversation(conv);
    return conv;
  }

  @Get(':id/messages')
  messages(@Req() req: any, @Param('id', ParseUUIDPipe) id: string, @Query('limit') limit?: string) {
    return this.chat.messages(id, req.user.id, limit ? Number(limit) : 50);
  }
}
