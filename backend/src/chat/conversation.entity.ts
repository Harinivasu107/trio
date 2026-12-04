import { Column, CreateDateColumn, Entity, JoinTable, ManyToMany, PrimaryGeneratedColumn } from 'typeorm';
import { User } from '../users/user.entity';

@Entity()
export class Conversation {
  @PrimaryGeneratedColumn('uuid') id: string;
  @Column({ default: false }) isGroup: boolean;
  @Column({ type: 'varchar', nullable: true }) title: string | null;
  @ManyToMany(() => User) @JoinTable() members: User[];
  @CreateDateColumn() createdAt: Date;
}
