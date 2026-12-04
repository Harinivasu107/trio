import { BadRequestException, ForbiddenException, Injectable, NotFoundException } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import { User } from '../users/user.entity';
import { CreateTaskDto, UpdateTaskDto } from './tasks.dto';
import { Task } from './task.entity';
import { Team } from './team.entity';

@Injectable()
export class TasksService {
  constructor(
    @InjectRepository(Team) private teams: Repository<Team>,
    @InjectRepository(Task) private tasks: Repository<Task>,
    @InjectRepository(User) private users: Repository<User>,
  ) {}

  private shapeTeam(t: Team) {
    return { id: t.id, name: t.name, members: (t.members || []).map((m) => ({ id: m.id, name: m.name, email: m.email })) };
  }

  private shapeTask(t: Task, teamId: string) {
    return {
      id: t.id, teamId, title: t.title, priority: t.priority, status: t.status, dueDate: t.dueDate,
      assignee: t.assignee ? { id: t.assignee.id, name: t.assignee.name } : null,
    };
  }

  async assertMember(teamId: string, userId: string) {
    const n = await this.teams.createQueryBuilder('t')
      .innerJoin('t.members', 'm', 'm.id = :userId', { userId })
      .where('t.id = :teamId', { teamId }).getCount();
    if (!n) throw new ForbiddenException('Not a member of this team');
  }

  async myTeams(userId: string) {
    const ids = await this.teams.createQueryBuilder('t')
      .innerJoin('t.members', 'm', 'm.id = :userId', { userId }).select('t.id', 'id').getRawMany();
    if (!ids.length) return [];
    const rows = await this.teams.createQueryBuilder('t')
      .leftJoinAndSelect('t.members', 'members')
      .where('t.id IN (:...ids)', { ids: ids.map((r) => r.id) }).getMany();
    return rows.map((t) => this.shapeTeam(t));
  }

  async createTeam(userId: string, name: string) {
    const me = await this.users.findOneByOrFail({ id: userId });
    const t = await this.teams.save(this.teams.create({ name: name.trim(), members: [me] }));
    return this.shapeTeam(t);
  }

  async addMember(teamId: string, userId: string, email: string) {
    await this.assertMember(teamId, userId);
    const user = await this.users.findOne({ where: { email: email.toLowerCase() } });
    if (!user) throw new NotFoundException('No user with that email');
    const team = await this.teams.findOneOrFail({ where: { id: teamId }, relations: ['members'] });
    if (!team.members.some((m) => m.id === user.id)) {
      team.members.push(user);
      await this.teams.save(team);
    }
    return this.shapeTeam(team);
  }

  async listTasks(teamId: string, userId: string) {
    await this.assertMember(teamId, userId);
    const rows = await this.tasks.find({ where: { team: { id: teamId } }, relations: ['assignee'], order: { createdAt: 'DESC' } });
    return rows.map((t) => this.shapeTask(t, teamId));
  }

  private async resolveAssignee(teamId: string, assigneeId?: string) {
    if (!assigneeId) return undefined;
    const team = await this.teams.findOneOrFail({ where: { id: teamId }, relations: ['members'] });
    const a = team.members.find((m) => m.id === assigneeId);
    if (!a) throw new BadRequestException('Assignee must be a team member');
    return a;
  }

  async createTask(teamId: string, userId: string, dto: CreateTaskDto) {
    await this.assertMember(teamId, userId);
    const createdBy = await this.users.findOneByOrFail({ id: userId });
    const assignee = await this.resolveAssignee(teamId, dto.assigneeId);
    const t = await this.tasks.save(this.tasks.create({
      team: { id: teamId }, title: dto.title.trim(), priority: dto.priority || 'medium',
      assignee: assignee ?? null, createdBy, dueDate: dto.dueDate ? new Date(dto.dueDate) : null,
    }));
    return this.shapeTask({ ...t, assignee: assignee ?? null } as Task, teamId);
  }

  async updateTask(taskId: string, userId: string, dto: UpdateTaskDto) {
    const task = await this.tasks.findOne({ where: { id: taskId }, relations: ['team', 'assignee'] });
    if (!task) throw new NotFoundException('Task not found');
    await this.assertMember(task.team.id, userId);
    if (dto.title !== undefined) task.title = dto.title.trim();
    if (dto.priority) task.priority = dto.priority;
    if (dto.status) task.status = dto.status;
    if (dto.dueDate) task.dueDate = new Date(dto.dueDate);
    if (dto.assigneeId) task.assignee = (await this.resolveAssignee(task.team.id, dto.assigneeId)) ?? null;
    await this.tasks.save(task);
    return this.shapeTask(task, task.team.id);
  }
}
