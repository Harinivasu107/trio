import { BadRequestException, Injectable, NotFoundException } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { In, Repository } from 'typeorm';
import { User } from '../users/user.entity';
import { PostLike } from './post-like.entity';
import { Post } from './post.entity';

@Injectable()
export class FeedService {
  constructor(
    @InjectRepository(Post) private posts: Repository<Post>,
    @InjectRepository(PostLike) private likes: Repository<PostLike>,
    @InjectRepository(User) private users: Repository<User>,
  ) {}

  async list(userId: string) {
    const rows = await this.posts.find({ relations: ['author'], order: { createdAt: 'DESC' }, take: 50 });
    if (!rows.length) return [];
    const likes = await this.likes.find({
      where: { post: { id: In(rows.map((p) => p.id)) } },
      relations: ['post', 'user'],
    });
    return rows.map((p) => {
      const l = likes.filter((x) => x.post.id === p.id);
      return {
        id: p.id,
        body: p.body,
        imageUrl: p.imageUrl,
        createdAt: p.createdAt,
        author: { id: p.author.id, name: p.author.name },
        likeCount: l.length,
        likedByMe: l.some((x) => x.user.id === userId),
      };
    });
  }

  async create(userId: string, body: string, imageUrl?: string) {
    const text = (body || '').trim();
    if (text.length > 500 || (!text && !imageUrl)) throw new BadRequestException('Post needs text (max 500 characters) or an image');
    if (imageUrl && !/^\/files\/[\w-]+\.(jpg|jpeg|png|webp)$/.test(imageUrl)) throw new BadRequestException('Invalid image');
    const author = await this.users.findOneByOrFail({ id: userId });
    const p = await this.posts.save(this.posts.create({ author, body: text, imageUrl: imageUrl ?? null }));
    return { id: p.id, body: p.body, imageUrl: p.imageUrl, createdAt: p.createdAt, author: { id: author.id, name: author.name }, likeCount: 0, likedByMe: false };
  }

  async toggleLike(userId: string, postId: string) {
    if (!(await this.posts.existsBy({ id: postId }))) throw new NotFoundException('Post not found');
    const existing = await this.likes.findOne({ where: { post: { id: postId }, user: { id: userId } } });
    if (existing) await this.likes.remove(existing);
    else await this.likes.save(this.likes.create({ post: { id: postId }, user: { id: userId } }));
    const likeCount = await this.likes.count({ where: { post: { id: postId } } });
    return { likeCount, likedByMe: !existing };
  }
}
