import { Column, CreateDateColumn, Entity, Index, ManyToOne, PrimaryGeneratedColumn } from 'typeorm';
import { User } from '../users/user.entity';

@Entity()
export class Post {
  @PrimaryGeneratedColumn('uuid') id: string;
  @ManyToOne(() => User) author: User;
  @Column('text') body: string;
  @Column({ type: 'varchar', nullable: true }) imageUrl: string | null;
  @Index() @CreateDateColumn() createdAt: Date;
}
