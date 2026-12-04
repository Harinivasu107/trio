import { Column, CreateDateColumn, Entity, JoinTable, ManyToMany, PrimaryGeneratedColumn } from 'typeorm';
import { User } from '../users/user.entity';

@Entity()
export class Team {
  @PrimaryGeneratedColumn('uuid') id: string;
  @Column() name: string;
  @ManyToMany(() => User) @JoinTable() members: User[];
  @CreateDateColumn() createdAt: Date;
}
