import { Module } from '@nestjs/common';
import { TypeOrmModule } from '@nestjs/typeorm';
import { User } from '../users/user.entity';
import { StoriesController } from './stories.controller';
import { StoriesService } from './stories.service';
import { Story } from './story.entity';

@Module({
  imports: [TypeOrmModule.forFeature([Story, User])],
  controllers: [StoriesController],
  providers: [StoriesService],
})
export class StoriesModule {}
