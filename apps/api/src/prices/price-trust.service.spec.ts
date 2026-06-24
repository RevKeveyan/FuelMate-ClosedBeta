import { PriceStatus } from '@prisma/client';
import { PriceTrustService } from './price-trust.service';

describe('PriceTrustService', () => {
  const service = new PriceTrustService();

  it('publishes normal price from trusted user', () => {
    const result = service.evaluate({
      price: 475,
      previousPrice: 470,
      areaAverage: 472,
      trustScore: 90,
      hasPhoto: false,
      recentRejections: 0,
    });
    expect(result.status).toBe(PriceStatus.PUBLISHED);
  });

  it('sends suspicious price to pending review', () => {
    const result = service.evaluate({
      price: 150,
      previousPrice: 470,
      areaAverage: 472,
      trustScore: 90,
      hasPhoto: false,
      recentRejections: 0,
    });
    expect(result.status).toBe(PriceStatus.PENDING_REVIEW);
    expect(result.reason).toBe('deviation_over_20_percent');
  });

  it('sends bad user price to pending review', () => {
    const result = service.evaluate({
      price: 475,
      previousPrice: 470,
      areaAverage: 472,
      trustScore: 5,
      hasPhoto: false,
      recentRejections: 0,
    });
    expect(result.status).toBe(PriceStatus.PENDING_REVIEW);
  });

  it('marks old price as expired', () => {
    const old = new Date(Date.now() - 9 * 60 * 60 * 1000);
    expect(service.isExpired(old)).toBe(true);
    expect(service.isExpired(new Date())).toBe(false);
  });

  it('freshUntil is reportedAt plus freshness window', () => {
    const reportedAt = new Date('2026-01-01T12:00:00Z');
    const freshUntil = service.freshUntil(reportedAt);
    expect(freshUntil.getTime() - reportedAt.getTime()).toBe(8 * 60 * 60 * 1000);
  });
});
