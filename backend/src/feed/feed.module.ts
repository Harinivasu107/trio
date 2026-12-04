import { Module } from '@nestjs/common';
import { TypeOrmModule } from '@nestjs/typeorm';
import { User } from '../users/user.entity';
import { FeedController } from './feed.controller';
import { FeedService } from './feed.service';
import { PostLike } from './post-like.entity';
import { Post } from './post.entity';

@Module({
  imports: [TypeOrmModule.forFeature([Post, PostLike, User])],
  controllers: [FeedController],
  providers: [FeedService],
})
export class FeedModule {}
