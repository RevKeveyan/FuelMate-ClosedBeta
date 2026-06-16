export function calculateDistance(currentOdometer: number, previousOdometer: number | null): number | null {
  if (previousOdometer == null) return null;
  const distance = currentOdometer - previousOdometer;
  if (distance < 0) throw new Error('Odometer cannot be lower than previous');
  return distance;
}

export function calculateConsumption(quantity: number, distanceKm: number): number | null {
  if (distanceKm <= 0) return null;
  return (quantity / distanceKm) * 100;
}

export function calculateCostPerKm(totalAmount: number, distanceKm: number): number | null {
  if (distanceKm <= 0) return null;
  return totalAmount / distanceKm;
}

export function calculateCostPer100Km(costPerKm: number): number {
  return costPerKm * 100;
}
