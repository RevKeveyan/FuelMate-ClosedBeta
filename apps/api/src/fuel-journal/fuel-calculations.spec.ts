import {
  calculateConsumption,
  calculateCostPer100Km,
  calculateCostPerKm,
  calculateDistance,
} from './fuel-calculations';

describe('Fuel calculations', () => {
  it('calculates distance', () => {
    expect(calculateDistance(120420, 120000)).toBe(420);
    expect(calculateDistance(120000, null)).toBeNull();
    expect(() => calculateDistance(119000, 120000)).toThrow();
  });

  it('calculates consumption', () => {
    expect(calculateConsumption(38, 420)).toBeCloseTo(9.05, 2);
  });

  it('calculates cost per km', () => {
    expect(calculateCostPerKm(19000, 420)).toBeCloseTo(45.24, 2);
    expect(calculateCostPer100Km(45.24)).toBeCloseTo(4524, 0);
  });
});
