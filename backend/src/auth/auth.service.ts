import { ConflictException, Injectable, UnauthorizedException } from '@nestjs/common';
import { JwtService } from '@nestjs/jwt';
import { InjectRepository } from '@nestjs/typeorm';
import * as bcrypt from 'bcrypt';
import { Repository } from 'typeorm';
import { User } from '../users/user.entity';
import { LoginDto, RegisterDto } from './auth.dto';

@Injectable()
export class AuthService {
  constructor(
    @InjectRepository(User) private users: Repository<User>,
    private jwt: JwtService,
  ) {}

  private publicUser(u: User) {
    return { id: u.id, email: u.email, name: u.name };
  }

  private token(u: User) {
    return this.jwt.sign({ sub: u.id });
  }

  async register(dto: RegisterDto) {
    const email = dto.email.toLowerCase();
    if (await this.users.findOne({ where: { email } })) {
      throw new ConflictException('Email already registered');
    }
    const passwordHash = await bcrypt.hash(dto.password, 12);
    const user = await this.users.save(this.users.create({ email, name: dto.name, passwordHash }));
    return { token: this.token(user), user: this.publicUser(user) };
  }

  async login(dto: LoginDto) {
    const user = await this.users.findOne({ where: { email: dto.email.toLowerCase() } });
    if (!user || !(await bcrypt.compare(dto.password, user.passwordHash))) {
      throw new UnauthorizedException('Invalid email or password');
    }
    return { token: this.token(user), user: this.publicUser(user) };
  }

  async me(id: string) {
    const user = await this.users.findOneOrFail({ where: { id } });
    return this.publicUser(user);
  }

  async lookup(email: string) {
    const user = await this.users.findOne({ where: { email: email.toLowerCase() } });
    return user ? this.publicUser(user) : null;
  }
}
