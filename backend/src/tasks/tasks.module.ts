import { Module } from '@nestjs/common';
import { TypeOrmModule } from '@nestjs/typeorm';
import { User } from '../users/user.entity';
import { Task } from './task.entity';
import { TasksController } from './tasks.controller';
import { TasksService } from './tasks.service';
import { Team } from './team.entity';

@Module({
  imports: [TypeOrmModule.forFeature([Team, Task, User])],
  controllers: [TasksController],
  providers: [TasksService],
})
export class TasksModule {}
