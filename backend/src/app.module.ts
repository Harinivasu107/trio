import { Module } from '@nestjs/common';
import { ConfigModule } from '@nestjs/config';
import { TypeOrmModule } from '@nestjs/typeorm';
import { AuthModule } from './auth/auth.module';
import { ChatModule } from './chat/chat.module';
import { User } from './users/user.entity';
import { Conversation } from './chat/conversation.entity';
import { Message } from './chat/message.entity';
import { FeedModule } from './feed/feed.module';
import { Post } from './feed/post.entity';
import { PostLike } from './feed/post-like.entity';
import { StoriesModule } from './stories/stories.module';
import { Story } from './stories/story.entity';
import { UploadsModule } from './uploads/uploads.module';
import { TasksModule } from './tasks/tasks.module';
import { Team } from './tasks/team.entity';
import { Task } from './tasks/task.entity';

@Module({
  imports: [
    ConfigModule.forRoot({ isGlobal: true }),
    TypeOrmModule.forRoot({
      type: 'postgres',
      host: process.env.DB_HOST || 'localhost',
      port: Number(process.env.DB_PORT || 5432),
      username: process.env.DB_USER || 'trio',
      password: process.env.DB_PASS || 'trio_pass',
      database: process.env.DB_NAME || 'trio',
      entities: [User, Conversation, Message, Post, PostLike, Team, Task, Story],
      synchronize: true, // dev only: use migrations in production
    }),
    AuthModule,
    ChatModule,
    FeedModule,
    TasksModule,
    StoriesModule,
    UploadsModule,
  ],
})
export class AppModule {}
