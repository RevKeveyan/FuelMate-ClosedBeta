import { PrismaClient } from '@prisma/client';

const prisma = new PrismaClient();

export async function getSeededStationId(name = 'Yerevan Center Fuel 1'): Promise<string> {
  const station = await prisma.station.findFirst({ where: { name } });
  if (!station) throw new Error(`Station not found: ${name}`);
  return station.id;
}

export async function getFuelTypeId(code = 'AI-95'): Promise<string> {
  const fuelType = await prisma.fuelType.findUnique({ where: { code } });
  if (!fuelType) throw new Error(`Fuel type not found: ${code}`);
  return fuelType.id;
}

export async function disconnectSeedHelper(): Promise<void> {
  await prisma.$disconnect();
}
