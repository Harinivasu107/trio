import { BadRequestException, Injectable } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { MoreThan, Repository } from 'typeorm';
import { User } from '../users/user.entity';
import { Story } from './story.entity';

@Injectable()
export class StoriesService {
  constructor(
    @InjectRepository(Story) private stories: Repository<Story>,
    @InjectRepository(User) private users: Repository<User>,
  ) {}

  async create(userId: string, mediaUrl: string, caption?: string) {
    if (!/^\/files\/[\w-]+\.(jpg|jpeg|png|webp)$/.test(mediaUrl)) throw new BadRequestException('Invalid media');
    const author = await this.users.findOneByOrFail({ id: userId });
    const s = await this.stories.save(this.stories.create({ author, mediaUrl, caption: caption?.slice(0, 200) ?? null }));
    return { id: s.id };
  }

  // Stories from the last 24 hours, grouped by author.
  async active() {
    const since = new Date(Date.now() - 24 * 60 * 60 * 1000);
    const rows = await this.stories.find({ where: { createdAt: MoreThan(since) }, relations: ['author'], order: { createdAt: 'ASC' } });
    const groups = new Map<string, { author: { id: string; name: string }; items: any[] }>();
    for (const s of rows) {
      if (!groups.has(s.author.id)) groups.set(s.author.id, { author: { id: s.author.id, name: s.author.name }, items: [] });
      groups.get(s.author.id)!.items.push({ id: s.id, mediaUrl: s.mediaUrl, caption: s.caption, createdAt: s.createdAt });
    }
    return Array.from(groups.values());
  }
}
