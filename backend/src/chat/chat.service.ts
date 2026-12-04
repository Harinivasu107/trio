import { BadRequestException, ForbiddenException, Injectable } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { In, Repository } from 'typeorm';
import { User } from '../users/user.entity';
import { Conversation } from './conversation.entity';
import { Message } from './message.entity';

const pub = (u: User) => ({ id: u.id, name: u.name, email: u.email });

@Injectable()
export class ChatService {
  constructor(
    @InjectRepository(Conversation) private convs: Repository<Conversation>,
    @InjectRepository(Message) private msgs: Repository<Message>,
    @InjectRepository(User) private users: Repository<User>,
  ) {}

  private shape(c: Conversation, last?: Message | null) {
    return {
      id: c.id,
      isGroup: c.isGroup,
      title: c.title,
      members: (c.members || []).map(pub),
      lastMessage: last ? { body: last.body, createdAt: last.createdAt, senderId: last.sender?.id } : null,
    };
  }

  async conversationIdsFor(userId: string): Promise<string[]> {
    const rows = await this.convs
      .createQueryBuilder('c')
      .innerJoin('c.members', 'm', 'm.id = :userId', { userId })
      .select('c.id', 'id')
      .getRawMany();
    return rows.map((r) => r.id);
  }

  async list(userId: string) {
    const ids = await this.conversationIdsFor(userId);
    if (!ids.length) return [];
    const convs = await this.convs.find({ where: { id: In(ids) }, relations: ['members'] });
    const out = [];
    for (const c of convs) {
      const last = await this.msgs.findOne({
        where: { conversation: { id: c.id } },
        relations: ['sender'],
        order: { createdAt: 'DESC' },
      });
      out.push(this.shape(c, last));
    }
    out.sort((a, b) => +new Date(b.lastMessage?.createdAt ?? 0) - +new Date(a.lastMessage?.createdAt ?? 0));
    return out;
  }

  async create(userId: string, memberIds: string[], title?: string) {
    const all = Array.from(new Set([userId, ...memberIds]));
    if (all.length < 2) throw new BadRequestException('Pick at least one other person');
    const members = await this.users.findBy({ id: In(all) });
    if (members.length !== all.length) throw new BadRequestException('Unknown user');
    const isGroup = all.length > 2;
    if (!isGroup) {
      for (const c of await this.convs.find({ where: { id: In(await this.conversationIdsFor(userId)) }, relations: ['members'] })) {
        if (!c.isGroup && c.members.length === 2 && c.members.every((m) => all.includes(m.id))) {
          return this.shape(c);
        }
      }
    }
    const saved = await this.convs.save(this.convs.create({ isGroup, title: isGroup ? title || 'New group' : null, members }));
    return this.shape(saved);
  }

  async assertMember(conversationId: string, userId: string) {
    const ids = await this.conversationIdsFor(userId);
    if (!ids.includes(conversationId)) throw new ForbiddenException('Not a member of this conversation');
  }

  async messages(conversationId: string, userId: string, limit = 50) {
    await this.assertMember(conversationId, userId);
    const rows = await this.msgs.find({
      where: { conversation: { id: conversationId } },
      relations: ['sender'],
      order: { createdAt: 'DESC' },
      take: Math.min(limit, 100),
    });
    return rows.reverse().map((m) => this.msgShape(m, conversationId));
  }

  private msgShape(m: Message, conversationId: string) {
    return { id: m.id, conversationId, body: m.body, createdAt: m.createdAt, sender: pub(m.sender) };
  }

  async send(conversationId: string, userId: string, body: string) {
    const text = (body || '').trim();
    if (!text || text.length > 4000) throw new BadRequestException('Message must be 1-4000 characters');
    await this.assertMember(conversationId, userId);
    const sender = await this.users.findOneByOrFail({ id: userId });
    const saved = await this.msgs.save(this.msgs.create({ conversation: { id: conversationId }, sender, body: text }));
    return this.msgShape({ ...saved, sender } as Message, conversationId);
  }
}
