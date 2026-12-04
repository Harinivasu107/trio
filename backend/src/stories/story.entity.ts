import { Column, CreateDateColumn, Entity, Index, ManyToOne, PrimaryGeneratedColumn } from 'typeorm';
import { User } from '../users/user.entity';

@Entity()
export class Story {
  @PrimaryGeneratedColumn('uuid') id: string;
  @ManyToOne(() => User, { onDelete: 'CASCADE' }) author: User;
  @Column() mediaUrl: string;
  @Column({ type: 'varchar', nullable: true }) caption: string | null;
  @Index() @CreateDateColumn() createdAt: Date;
}
