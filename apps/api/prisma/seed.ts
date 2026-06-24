import { PrismaClient, RoleName, PriceStatus } from '@prisma/client';
import * as argon2 from 'argon2';

const prisma = new PrismaClient();

const FUEL_TYPES = [
  { code: 'AI-92', nameRu: 'АИ-92', nameEn: 'AI-92', nameHy: 'ԱԻ-92', unit: 'liter', sortOrder: 1 },
  { code: 'AI-95', nameRu: 'АИ-95', nameEn: 'AI-95', nameHy: 'ԱԻ-95', unit: 'liter', sortOrder: 2 },
  { code: 'AI-98', nameRu: 'АИ-98', nameEn: 'AI-98', nameHy: 'ԱԻ-98', unit: 'liter', sortOrder: 3 },
  { code: 'DIESEL', nameRu: 'Дизель', nameEn: 'Diesel', nameHy: 'Դիզել', unit: 'liter', sortOrder: 4 },
  { code: 'GAS', nameRu: 'Газ', nameEn: 'Gas', nameHy: 'Գազ', unit: 'liter', sortOrder: 5 },
  { code: 'METHANE', nameRu: 'Метан', nameEn: 'Methane', nameHy: 'Մեթան', unit: 'm3', sortOrder: 6 },
  { code: 'CNG', nameRu: 'CNG', nameEn: 'CNG', nameHy: 'CNG', unit: 'm3', sortOrder: 7 },
  { code: 'LPG', nameRu: 'LPG', nameEn: 'LPG', nameHy: 'LPG', unit: 'liter', sortOrder: 8 },
  { code: 'EV', nameRu: 'Электрозарядка', nameEn: 'EV Charging', nameHy: 'Էլեկտրամատակարարում', unit: 'kwh', sortOrder: 9 },
];

const ACHIEVEMENTS = [
  { code: 'first_price_update', titleRu: 'Первое обновление', titleEn: 'First price update', titleHy: 'Առաջին թարմացում', descriptionRu: 'Вы обновили первую цену', descriptionEn: 'You updated your first price', descriptionHy: 'Դուք թարմացրել եք առաջին գինը' },
  { code: 'price_updates_10', titleRu: '10 обновлений', titleEn: '10 updates', titleHy: '10 թարմացում', descriptionRu: '10 обновлений цен', descriptionEn: '10 price updates', descriptionHy: '10 գնի թարմացում' },
  { code: 'price_updates_50', titleRu: '50 обновлений', titleEn: '50 updates', titleHy: '50 թարմացում', descriptionRu: '50 обновлений цен', descriptionEn: '50 price updates', descriptionHy: '50 գնի թարմացում' },
  { code: 'price_updates_100', titleRu: '100 обновлений', titleEn: '100 updates', titleHy: '100 թարմացում', descriptionRu: '100 обновлений цен', descriptionEn: '100 price updates', descriptionHy: '100 գնի թարմացում' },
  { code: 'first_fuel_entry', titleRu: 'Первая заправка', titleEn: 'First refuel', titleHy: 'Առաջին լիցքավորում', descriptionRu: 'Первая запись в журнале', descriptionEn: 'First fuel journal entry', descriptionHy: 'Առաջին մատյան գրառում' },
  { code: 'fuel_entries_10', titleRu: '10 заправок', titleEn: '10 refuels', titleHy: '10 լիցքավորում', descriptionRu: '10 записей в журнале', descriptionEn: '10 journal entries', descriptionHy: '10 մատյան գրառում' },
];

const STATIONS: Array<{
  name: string;
  address: string;
  lat: number;
  lng: number;
  brand: string;
  extraFuels?: string[];
}> = [
  { name: 'Yerevan Center Fuel 1', address: 'Amiryan 1, Yerevan', lat: 40.1772, lng: 44.5035, brand: 'FuelMate' },
  { name: 'Yerevan Center Fuel 2', address: 'Mashtots 10, Yerevan', lat: 40.1811, lng: 44.5142, brand: 'FuelMate' },
  { name: 'Yerevan North Fuel', address: 'Komitas 25, Yerevan', lat: 40.2056, lng: 44.5198, brand: 'Ararat Oil' },
  { name: 'Yerevan South Fuel', address: 'Arshakunyats 50, Yerevan', lat: 40.1523, lng: 44.4891, brand: 'Flash' },
  { name: 'Abovyan Fuel', address: 'Abovyan Central', lat: 40.2739, lng: 44.6256, brand: 'Abovyan Gas' },
  { name: 'Gyumri Fuel', address: 'Gyumri Central', lat: 40.7894, lng: 43.8475, brand: 'Gyumri Oil' },
  { name: 'Vanadzor Fuel', address: 'Vanadzor Central', lat: 40.8123, lng: 44.4883, brand: 'Lori Fuel' },
  { name: 'Yerevan West Fuel', address: 'Baghramyan 15, Yerevan', lat: 40.1912, lng: 44.4923, brand: 'FuelMate' },
  { name: 'Yerevan East Fuel', address: 'Arin Berd 5, Yerevan', lat: 40.1689, lng: 44.5512, brand: 'Flash' },
  { name: 'Yerevan Airport Fuel', address: 'Airport Rd, Yerevan', lat: 40.1473, lng: 44.3959, brand: 'Ararat Oil' },
  { name: 'Yerevan Mall Fuel', address: 'Dalma Mall, Yerevan', lat: 40.1956, lng: 44.4678, brand: 'FuelMate' },
  { name: 'Yerevan Ring Fuel', address: 'Ring Rd 12, Yerevan', lat: 40.1623, lng: 44.5234, brand: 'Flash' },
  { name: 'Yerevan Hills Fuel', address: 'Nork 3, Yerevan', lat: 40.2134, lng: 44.5345, brand: 'Ararat Oil' },
  { name: 'Yerevan River Fuel', address: 'Hrazdan 8, Yerevan', lat: 40.1745, lng: 44.4789, brand: 'FuelMate' },
  { name: 'Yerevan Park Fuel', address: 'Victory Park, Yerevan', lat: 40.1989, lng: 44.5312, brand: 'Flash' },
  { name: 'Yerevan Metro Fuel', address: 'Barekamutyun, Yerevan', lat: 40.2012, lng: 44.4912, brand: 'Ararat Oil' },
  { name: 'Yerevan Bridge Fuel', address: 'Haghtanak Bridge, Yerevan', lat: 40.1834, lng: 44.5012, brand: 'FuelMate' },
  { name: 'Yerevan Station Fuel', address: 'Railway Station, Yerevan', lat: 40.1798, lng: 44.5089, brand: 'Flash' },
  { name: 'Yerevan Market Fuel', address: 'GUM Market, Yerevan', lat: 40.1712, lng: 44.5123, brand: 'Ararat Oil' },
  { name: 'Yerevan Tech Fuel', address: 'Technopark, Yerevan', lat: 40.1567, lng: 44.4678, brand: 'FuelMate' },
  { name: 'Gulf Yerevan Central', address: 'Tigran Mets 15, Yerevan', lat: 40.179, lng: 44.509, brand: 'Gulf', extraFuels: ['LPG', 'METHANE', 'GAS'] },
  { name: 'Gulf Yerevan North', address: 'Baghramyan 55, Yerevan', lat: 40.1985, lng: 44.4945, brand: 'Gulf', extraFuels: ['LPG', 'METHANE'] },
  { name: 'Gulf Yerevan South', address: 'Arshakunyats 22, Yerevan', lat: 40.158, lng: 44.492, brand: 'Gulf', extraFuels: ['LPG', 'METHANE', 'AI-95'] },
];

async function ensureRole(name: RoleName) {
  return prisma.role.upsert({ where: { name }, update: {}, create: { name } });
}

async function createUser(
  email: string,
  password: string,
  displayName: string,
  role: RoleName,
  trustScore = 50,
) {
  const roleRecord = await ensureRole(role);
  const passwordHash = await argon2.hash(password, { type: argon2.argon2id });

  const user = await prisma.user.upsert({
    where: { email },
    update: { passwordHash, displayName },
    create: {
      email,
      passwordHash,
      displayName,
      roles: { create: { roleId: roleRecord.id } },
      trustScore: { create: { score: trustScore } },
      bannerSettings: { create: {} },
      notificationSettings: { create: {} },
    },
  });

  await prisma.userTrustScore.upsert({
    where: { userId: user.id },
    update: { score: trustScore },
    create: { userId: user.id, score: trustScore },
  });

  return user;
}

async function createStatsEntries(carId: string, userId: string, fuelTypeId: string) {
  const year = new Date().getFullYear();
  const statsEntries = [
    { odometer: 120000, quantity: 40, totalAmount: 20000, filledAt: new Date(year, 0, 10) },
    { odometer: 120200, quantity: 35, totalAmount: 17500, filledAt: new Date(year, 0, 20) },
    { odometer: 120420, quantity: 38, totalAmount: 19000, filledAt: new Date(year, 1, 1) },
    { odometer: 120600, quantity: 36, totalAmount: 18000, filledAt: new Date(year, 1, 15) },
    { odometer: 120850, quantity: 40, totalAmount: 20000, filledAt: new Date(year, 2, 5) },
    { odometer: 121100, quantity: 39, totalAmount: 19500, filledAt: new Date(year, 2, 20) },
    { odometer: 121350, quantity: 37, totalAmount: 18500, filledAt: new Date(year, 2, 28) },
  ];
  let prevOdometer: number | null = null;
  for (const entry of statsEntries) {
    const distance = prevOdometer != null ? entry.odometer - prevOdometer : null;
    const consumption = distance && distance > 0 ? (Number(entry.quantity) / distance) * 100 : null;
    const costPerKm = distance && distance > 0 ? entry.totalAmount / distance : null;
    await prisma.fuelEntry.create({
      data: {
        userId,
        carId,
        fuelTypeId,
        pricePerUnit: 500,
        quantity: entry.quantity,
        totalAmount: entry.totalAmount,
        odometer: entry.odometer,
        distanceSinceLast: distance,
        consumptionPer100: consumption,
        costPerKm,
        costPer100Km: costPerKm ? costPerKm * 100 : null,
        filledAt: entry.filledAt,
      },
    });
    prevOdometer = entry.odometer;
  }
}

async function main() {
  for (const ft of FUEL_TYPES) {
    await prisma.fuelType.upsert({
      where: { code: ft.code },
      update: ft,
      create: ft,
    });
  }

  for (const a of ACHIEVEMENTS) {
    await prisma.achievement.upsert({
      where: { code: a.code },
      update: a,
      create: a,
    });
  }

  const user = await createUser('user@test.com', 'User123456', 'Test User', RoleName.USER, 90);
  const moderator = await createUser('moderator@test.com', 'Moderator123456', 'Test Moderator', RoleName.MODERATOR, 80);
  const admin = await createUser('admin@test.com', 'Admin123456', 'Test Admin', RoleName.ADMIN, 100);
  const newUser = await createUser('newuser@test.com', 'User123456', 'New User', RoleName.USER, 30);
  const badUser = await createUser('baduser@test.com', 'User123456', 'Bad User', RoleName.USER, 5);

  const ai95 = await prisma.fuelType.findUnique({ where: { code: 'AI-95' } });
  const ai92 = await prisma.fuelType.findUnique({ where: { code: 'AI-92' } });
  const diesel = await prisma.fuelType.findUnique({ where: { code: 'DIESEL' } });
  const lpg = await prisma.fuelType.findUnique({ where: { code: 'LPG' } });
  const methane = await prisma.fuelType.findUnique({ where: { code: 'METHANE' } });
  const gas = await prisma.fuelType.findUnique({ where: { code: 'GAS' } });

  const fuelByCode = new Map(
    [ai95, ai92, diesel, lpg, methane, gas]
      .filter((ft): ft is NonNullable<typeof ft> => ft != null)
      .map((ft) => [ft.code, ft] as const),
  );

  for (const s of STATIONS) {
    const brand = await prisma.brand.upsert({
      where: { name: s.brand },
      update: {},
      create: { name: s.brand },
    });

    const existing = await prisma.station.findFirst({ where: { name: s.name } });
    const baseFuels = [ai95, ai92, diesel].filter((ft): ft is NonNullable<typeof ft> => ft != null);
    const extraFuels = (s.extraFuels ?? [])
      .map((code) => fuelByCode.get(code))
      .filter((ft): ft is NonNullable<typeof ft> => ft != null);
    const fuelIds = [...new Map([...baseFuels, ...extraFuels].map((ft) => [ft.id, ft])).values()];

    const station = existing ?? await prisma.station.create({
      data: {
        name: s.name,
        address: s.address,
        latitude: s.lat,
        longitude: s.lng,
        brandId: brand.id,
        openingHours: { mon: '00:00-24:00', sun: '00:00-24:00' },
        fuels: {
          create: fuelIds.map((ft) => ({ fuelTypeId: ft.id })),
        },
      },
    });

    if (existing && extraFuels.length > 0) {
      for (const ft of extraFuels) {
        await prisma.stationFuel.upsert({
          where: { stationId_fuelTypeId: { stationId: station.id, fuelTypeId: ft.id } },
          update: {},
          create: { stationId: station.id, fuelTypeId: ft.id },
        });
      }
    }

    await prisma.$executeRaw`
      UPDATE stations
      SET location = ST_SetSRID(ST_MakePoint(${s.lng}, ${s.lat}), 4326)::geography
      WHERE id = ${station.id}::uuid
    `.catch(() => undefined);

    if (ai95 && s.name === 'Yerevan Center Fuel 1') {
      const existingPrices = await prisma.priceReport.count({
        where: { stationId: station.id, fuelTypeId: ai95.id },
      });
      if (existingPrices === 0) {
        await prisma.priceReport.createMany({
          data: [
            { stationId: station.id, fuelTypeId: ai95.id, userId: user.id, price: 470, status: PriceStatus.PUBLISHED },
            { stationId: station.id, fuelTypeId: ai95.id, userId: user.id, price: 475, status: PriceStatus.PUBLISHED },
          ],
        });
      }
    }

    if (ai95 && s.name === 'Yerevan Center Fuel 2') {
      const existing = await prisma.priceReport.count({
        where: { stationId: station.id, fuelTypeId: ai95.id },
      });
      if (existing === 0) {
        const pendingReport = await prisma.priceReport.create({
          data: {
            stationId: station.id,
            fuelTypeId: ai95.id,
            userId: badUser.id,
            price: 460,
            status: PriceStatus.PENDING_REVIEW,
          },
        });
        const existingCase = await prisma.priceModerationCase.findFirst({
          where: { priceReportId: pendingReport.id },
        });
        if (!existingCase) {
          await prisma.priceModerationCase.create({
            data: { priceReportId: pendingReport.id, status: 'open' },
          });
        }
      }
    }

    if (lpg && s.brand === 'Gulf' && (s.extraFuels ?? []).includes('LPG')) {
      const existingLpgPrices = await prisma.priceReport.count({
        where: { stationId: station.id, fuelTypeId: lpg.id },
      });
      if (existingLpgPrices === 0) {
        await prisma.priceReport.create({
          data: {
            stationId: station.id,
            fuelTypeId: lpg.id,
            userId: user.id,
            price: s.name === 'Gulf Yerevan Central' ? 280 : 285,
            status: PriceStatus.PUBLISHED,
          },
        });
      }
    }
  }

  let car = await prisma.car.findFirst({
    where: { userId: user.id, make: 'Toyota', model: 'Camry' },
  });
  if (!car) {
    car = await prisma.car.create({
      data: {
        userId: user.id,
        make: 'Toyota',
        model: 'Camry',
        year: 2018,
        fuelTypeId: ai95?.id,
        tankVolume: 60,
        averageConsumption: 9.5,
        isActive: true,
      },
    });
  }

  if (ai95 && car) {
    const entryCount = await prisma.fuelEntry.count({ where: { userId: user.id, carId: car.id } });
    if (entryCount === 0) {
      await createStatsEntries(car.id, user.id, ai95.id);
    } else {
      const year = new Date().getFullYear();
      const currentYearCount = await prisma.fuelEntry.count({
        where: {
          userId: user.id,
          carId: car.id,
          filledAt: { gte: new Date(year, 0, 1) },
        },
      });
      if (currentYearCount === 0 && ai95) {
        await createStatsEntries(car.id, user.id, ai95.id);
      }
    }
  }

  const centerStation = await prisma.station.findFirst({ where: { name: 'Yerevan Center Fuel 1' } });
  if (centerStation) {
    await prisma.favorite.upsert({
      where: { userId_stationId: { userId: user.id, stationId: centerStation.id } },
      update: {},
      create: { userId: user.id, stationId: centerStation.id },
    });
  }

  console.log('Seed completed:', {
    user: user.email,
    moderator: moderator.email,
    admin: admin.email,
    newUser: newUser.email,
    badUser: badUser.email,
  });
}

main()
  .catch((e) => {
    console.error(e);
    process.exit(1);
  })
  .finally(() => prisma.$disconnect());
