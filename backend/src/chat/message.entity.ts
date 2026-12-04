import { Column, CreateDateColumn, Entity, Index, ManyToOne, PrimaryGeneratedColumn } from 'typeorm';
import { User } from '../users/user.entity';
import { Conversation } from './conversation.entity';

@Entity()
export class Message {
  @PrimaryGeneratedColumn('uuid') id: string;
  @Index() @ManyToOne(() => Conversation, { onDelete: 'CASCADE' }) conversation: Conversation;
  @ManyToOne(() => User) sender: User;
  @Column('text') body: string;
  @Index() @CreateDateColumn() createdAt: Date;
}
