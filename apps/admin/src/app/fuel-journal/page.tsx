'use client';

import { useQuery } from '@tanstack/react-query';
import { AdminShell } from '@/components/admin-shell';
import { apiFetch } from '@/lib/api';

export default function FuelJournalPage() {
  const token = typeof window !== 'undefined' ? localStorage.getItem('accessToken') ?? undefined : undefined;

  const { data, isLoading, error } = useQuery({
    queryKey: ['admin-fuel-entries'],
    queryFn: () => apiFetch<unknown[]>('/admin/fuel-entries', token),
    enabled: Boolean(token),
  });

  return (
    <AdminShell>
      <h2 className="text-2xl font-bold mb-6">Fuel Journal</h2>
      {isLoading && <p>Loading...</p>}
      {error && <p className="text-red-600">Failed to load fuel entries</p>}
      <div className="space-y-3">
        {(data ?? []).map((item: any) => (
          <div key={item.id} className="bg-white p-4 rounded shadow">
            <p className="font-medium">
              {item.car?.make} {item.car?.model} — {item.totalAmount} AMD
            </p>
            <p className="text-sm text-slate-500">
              {item.user?.email} | Odometer: {item.odometer}
              {item.consumptionPer100 != null && ` | ${item.consumptionPer100.toFixed(2)} L/100km`}
            </p>
          </div>
        ))}
      </div>
    </AdminShell>
  );
}
