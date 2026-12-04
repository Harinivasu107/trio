import { JwtService } from '@nestjs/jwt';
import {
  ConnectedSocket, MessageBody, OnGatewayConnection, SubscribeMessage,
  WebSocketGateway, WebSocketServer,
} from '@nestjs/websockets';
import { Server, Socket } from 'socket.io';
import { ChatService } from './chat.service';

@WebSocketGateway({ cors: { origin: '*' } })
export class ChatGateway implements OnGatewayConnection {
  @WebSocketServer() server: Server;

  constructor(private jwt: JwtService, private chat: ChatService) {}

  async handleConnection(client: Socket) {
    try {
      const token = client.handshake.auth?.token as string;
      const { sub } = this.jwt.verify(token);
      client.data.userId = sub;
      client.join(`user:${sub}`);
      for (const id of await this.chat.conversationIdsFor(sub)) client.join(`conv:${id}`);
    } catch {
      client.disconnect(true);
    }
  }

  // Called by the REST controller when a new conversation is created.
  announceConversation(conv: { id: string; members: { id: string }[] }) {
    for (const m of conv.members) {
      this.server.in(`user:${m.id}`).socketsJoin(`conv:${conv.id}`);
      this.server.to(`user:${m.id}`).emit('conversation:new', conv);
    }
  }

  @SubscribeMessage('message:send')
  async onSend(
    @ConnectedSocket() client: Socket,
    @MessageBody() data: { conversationId: string; body: string },
  ) {
    try {
      const msg = await this.chat.send(data.conversationId, client.data.userId, data.body);
      this.server.to(`conv:${data.conversationId}`).emit('message:new', msg);
      return { ok: true };
    } catch (e: any) {
      return { ok: false, error: e?.message || 'Failed' };
    }
  }

  @SubscribeMessage('typing')
  onTyping(@ConnectedSocket() client: Socket, @MessageBody() data: { conversationId: string }) {
    client.to(`conv:${data.conversationId}`).emit('typing', {
      conversationId: data.conversationId,
      userId: client.data.userId,
    });
  }
}
