import { Body, Controller, Get, Param, ParseUUIDPipe, Patch, Post, Req, UseGuards } from '@nestjs/common';
import { JwtAuthGuard } from '../auth/jwt-auth.guard';
import { AddMemberDto, CreateTaskDto, CreateTeamDto, UpdateTaskDto } from './tasks.dto';
import { TasksService } from './tasks.service';

@UseGuards(JwtAuthGuard)
@Controller()
export class TasksController {
  constructor(private svc: TasksService) {}

  @Get('teams') teams(@Req() req: any) { return this.svc.myTeams(req.user.id); }
  @Post('teams') createTeam(@Req() req: any, @Body() dto: CreateTeamDto) { return this.svc.createTeam(req.user.id, dto.name); }

  @Post('teams/:id/members')
  addMember(@Req() req: any, @Param('id', ParseUUIDPipe) id: string, @Body() dto: AddMemberDto) {
    return this.svc.addMember(id, req.user.id, dto.email);
  }

  @Get('teams/:id/tasks')
  list(@Req() req: any, @Param('id', ParseUUIDPipe) id: string) { return this.svc.listTasks(id, req.user.id); }

  @Post('teams/:id/tasks')
  create(@Req() req: any, @Param('id', ParseUUIDPipe) id: string, @Body() dto: CreateTaskDto) {
    return this.svc.createTask(id, req.user.id, dto);
  }

  @Patch('tasks/:id')
  update(@Req() req: any, @Param('id', ParseUUIDPipe) id: string, @Body() dto: UpdateTaskDto) {
    return this.svc.updateTask(id, req.user.id, dto);
  }
}
