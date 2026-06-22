'use client';

import Link from 'next/link';
import { usePathname } from 'next/navigation';

const nav = [
  { href: '/dashboard', label: 'Dashboard' },
  { href: '/users', label: 'Users' },
  { href: '/stations', label: 'Stations' },
  { href: '/fuel-types', label: 'Fuel Types' },
  { href: '/prices', label: 'Prices' },
  { href: '/moderation', label: 'Moderation' },
  { href: '/reviews', label: 'Reviews' },
  { href: '/fuel-journal', label: 'Fuel Journal' },
  { href: '/banners', label: 'Banners' },
  { href: '/notifications', label: 'Notifications' },
  { href: '/achievements', label: 'Achievements' },
  { href: '/analytics', label: 'Analytics' },
];

export function AdminShell({ children }: { children: React.ReactNode }) {
  const pathname = usePathname();

  return (
    <div className="min-h-screen flex">
      <aside className="w-64 bg-slate-900 text-white p-4">
        <h1 className="text-xl font-bold mb-8">FuelMate Admin</h1>
        <nav className="space-y-2">
          {nav.map((item) => (
            <Link
              key={item.href}
              href={item.href}
              className={`block px-3 py-2 rounded ${
                pathname.startsWith(item.href) ? 'bg-emerald-600' : 'hover:bg-slate-800'
              }`}
            >
              {item.label}
            </Link>
          ))}
        </nav>
      </aside>
      <main className="flex-1 p-8">{children}</main>
    </div>
  );
}
