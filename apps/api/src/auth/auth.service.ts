import {
  ConflictException,
  Injectable,
  UnauthorizedException,
} from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { JwtService } from '@nestjs/jwt';
import { OAuth2Client } from 'google-auth-library';
import { RoleName } from '@prisma/client';
import { PrismaService } from '../prisma/prisma.module';
import { PasswordService } from './password.service';
import { TokenService, TokenPair } from './token.service';
import {
  AppleAuthDto,
  GoogleAuthDto,
  LoginDto,
  RegisterDto,
} from './dto/auth.dto';

@Injectable()
export class AuthService {
  private googleClient: OAuth2Client | null = null;

  constructor(
    private readonly prisma: PrismaService,
    private readonly passwordService: PasswordService,
    private readonly tokenService: TokenService,
    private readonly jwtService: JwtService,
    private readonly config: ConfigService,
  ) {
    const googleClientId = this.config.get<string>('GOOGLE_CLIENT_ID');
    if (googleClientId) {
      this.googleClient = new OAuth2Client(googleClientId);
    }
  }

  async register(dto: RegisterDto): Promise<TokenPair> {
    const existing = await this.prisma.user.findUnique({ where: { email: dto.email } });
    if (existing) throw new ConflictException('Email already registered');

    const passwordHash = await this.passwordService.hash(dto.password);
    const userRole = await this.ensureRole(RoleName.USER);

    const user = await this.prisma.user.create({
      data: {
        email: dto.email,
        passwordHash,
        displayName: dto.displayName ?? dto.email.split('@')[0],
        roles: { create: { roleId: userRole.id } },
        trustScore: { create: { score: 50 } },
        bannerSettings: { create: {} },
        notificationSettings: { create: {} },
      },
      include: { roles: { include: { role: true } } },
    });

    return this.issueTokens(user.id, user.email, this.extractRoles(user.roles));
  }

  async login(dto: LoginDto): Promise<TokenPair> {
    const user = await this.prisma.user.findUnique({
      where: { email: dto.email },
      include: { roles: { include: { role: true } } },
    });
    if (!user?.passwordHash) throw new UnauthorizedException('Invalid credentials');
    if (user.isBlocked) throw new UnauthorizedException('Account blocked');

    await this.passwordService.verifyOrThrow(user.passwordHash, dto.password);
    return this.issueTokens(user.id, user.email, this.extractRoles(user.roles));
  }

  async refresh(refreshToken: string): Promise<TokenPair> {
    const hash = this.tokenService.hashRefreshToken(refreshToken);
    const session = await this.prisma.userSession.findFirst({
      where: {
        refreshTokenHash: hash,
        revokedAt: null,
        expiresAt: { gt: new Date() },
      },
      include: {
        user: { include: { roles: { include: { role: true } } } },
      },
    });
    if (!session) throw new UnauthorizedException('Invalid refresh token');

    await this.prisma.userSession.update({
      where: { id: session.id },
      data: { revokedAt: new Date() },
    });

    return this.issueTokens(
      session.user.id,
      session.user.email,
      this.extractRoles(session.user.roles),
    );
  }

  async logout(refreshToken: string): Promise<void> {
    const hash = this.tokenService.hashRefreshToken(refreshToken);
    await this.prisma.userSession.updateMany({
      where: { refreshTokenHash: hash, revokedAt: null },
      data: { revokedAt: new Date() },
    });
  }

  async googleAuth(dto: GoogleAuthDto): Promise<TokenPair> {
    if (!this.googleClient) throw new UnauthorizedException('Google auth not configured');

    const ticket = await this.googleClient.verifyIdToken({
      idToken: dto.idToken,
      audience: this.config.get<string>('GOOGLE_CLIENT_ID'),
    });
    const payload = ticket.getPayload();
    if (!payload?.sub) throw new UnauthorizedException('Invalid Google token');

    const user = await this.findOrCreateSocialUser({
      googleId: payload.sub,
      email: payload.email,
      displayName: payload.name,
      avatarUrl: payload.picture,
    });

    return this.issueTokens(user.id, user.email, user.roles);
  }

  async appleAuth(dto: AppleAuthDto): Promise<TokenPair> {
    const appleSub = this.decodeAppleSub(dto.idToken);
    if (!appleSub) throw new UnauthorizedException('Invalid Apple token');

    const user = await this.findOrCreateSocialUser({
      appleId: appleSub,
      displayName: dto.displayName,
    });

    return this.issueTokens(user.id, user.email, user.roles);
  }

  private decodeAppleSub(idToken: string): string | null {
    try {
      const parts = idToken.split('.');
      if (parts.length < 2) return null;
      const payload = JSON.parse(Buffer.from(parts[1], 'base64url').toString());
      return typeof payload.sub === 'string' ? payload.sub : null;
    } catch {
      return null;
    }
  }

  private async findOrCreateSocialUser(params: {
    googleId?: string;
    appleId?: string;
    email?: string | null;
    displayName?: string | null;
    avatarUrl?: string | null;
  }): Promise<{ id: string; email: string | null; roles: RoleName[] }> {
    let user = params.googleId
      ? await this.prisma.user.findUnique({ where: { googleId: params.googleId } })
      : params.appleId
        ? await this.prisma.user.findUnique({ where: { appleId: params.appleId } })
        : null;

    if (!user && params.email) {
      user = await this.prisma.user.findUnique({ where: { email: params.email } });
      if (user) {
        user = await this.prisma.user.update({
          where: { id: user.id },
          data: {
            googleId: params.googleId ?? undefined,
            appleId: params.appleId ?? undefined,
            avatarUrl: params.avatarUrl ?? undefined,
          },
        });
      }
    }

    if (!user) {
      const userRole = await this.ensureRole(RoleName.USER);
      user = await this.prisma.user.create({
        data: {
          email: params.email ?? null,
          googleId: params.googleId,
          appleId: params.appleId,
          displayName: params.displayName ?? 'Driver',
          avatarUrl: params.avatarUrl,
          roles: { create: { roleId: userRole.id } },
          trustScore: { create: { score: 50 } },
          bannerSettings: { create: {} },
          notificationSettings: { create: {} },
        },
      });
    }

    const roles = await this.prisma.userRole.findMany({
      where: { userId: user.id },
      include: { role: true },
    });

    return {
      id: user.id,
      email: user.email,
      roles: this.extractRoles(roles),
    };
  }

  private async issueTokens(
    userId: string,
    email: string | null,
    roles: RoleName[],
  ): Promise<TokenPair> {
    const accessToken = this.tokenService.generateAccessToken(userId, email, roles);
    const refreshToken = this.tokenService.generateRefreshToken();
    const refreshHash = this.tokenService.hashRefreshToken(refreshToken);

    await this.prisma.userSession.create({
      data: {
        userId,
        refreshTokenHash: refreshHash,
        expiresAt: this.tokenService.getRefreshExpiry(),
      },
    });

    return {
      accessToken,
      refreshToken,
      expiresIn: this.tokenService.getAccessExpiresInSeconds(),
    };
  }

  private async ensureRole(name: RoleName) {
    return this.prisma.role.upsert({
      where: { name },
      update: {},
      create: { name },
    });
  }

  private extractRoles(
    userRoles: { role: { name: RoleName } }[],
  ): RoleName[] {
    return userRoles.map((ur) => ur.role.name);
  }
}
