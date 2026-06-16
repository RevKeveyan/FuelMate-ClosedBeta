'use client';

import { AdminShell } from '@/components/admin-shell';

export default function StationsPage() {
  return (
    <AdminShell>
      <h2 className="text-2xl font-bold mb-6">Stations</h2>
      <p className="text-slate-600">Manage fuel stations via API or seed data.</p>
    </AdminShell>
  );
}
