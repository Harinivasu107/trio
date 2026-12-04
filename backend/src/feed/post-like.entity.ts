import { Entity, ManyToOne, PrimaryGeneratedColumn, Unique } from 'typeorm';
import { User } from '../users/user.entity';
import { Post } from './post.entity';

@Entity()
@Unique(['post', 'user'])
export class PostLike {
  @PrimaryGeneratedColumn('uuid') id: string;
  @ManyToOne(() => Post, { onDelete: 'CASCADE' }) post: Post;
  @ManyToOne(() => User, { onDelete: 'CASCADE' }) user: User;
}
