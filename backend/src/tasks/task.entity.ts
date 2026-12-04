import { Column, CreateDateColumn, Entity, Index, ManyToOne, PrimaryGeneratedColumn } from 'typeorm';
import { User } from '../users/user.entity';
import { Team } from './team.entity';

@Entity()
export class Task {
  @PrimaryGeneratedColumn('uuid') id: string;
  @Index() @ManyToOne(() => Team, { onDelete: 'CASCADE' }) team: Team;
  @Column() title: string;
  @Column({ default: 'medium' }) priority: string; // low | medium | high
  @Column({ default: 'todo' }) status: string; // todo | in_progress | done
  @ManyToOne(() => User, { nullable: true }) assignee: User | null;
  @ManyToOne(() => User) createdBy: User;
  @Column({ type: 'timestamptz', nullable: true }) dueDate: Date | null;
  @CreateDateColumn() createdAt: Date;
}
