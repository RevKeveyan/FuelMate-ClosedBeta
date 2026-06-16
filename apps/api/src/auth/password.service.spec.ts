import * as argon2 from 'argon2';
import { PasswordService } from './password.service';

describe('PasswordService', () => {
  const service = new PasswordService();

  it('hashes and verifies password', async () => {
    const hash = await service.hash('User123456');
    expect(hash).not.toBe('User123456');
    expect(await service.verify(hash, 'User123456')).toBe(true);
    expect(await service.verify(hash, 'wrong')).toBe(false);
  });
});

describe('Argon2id', () => {
  it('uses argon2id', async () => {
    const hash = await argon2.hash('test', { type: argon2.argon2id });
    expect(hash.startsWith('$argon2id$')).toBe(true);
  });
});
