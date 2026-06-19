'use client';

import { useQuery } from '@tanstack/react-query';
import { AdminShell } from '@/components/admin-shell';
import { apiFetch } from '@/lib/api';

export default function PricesPage() {
  const token = typeof window !== 'undefined' ? localStorage.getItem('accessToken') ?? undefined : undefined;

  const { data, isLoading, error } = useQuery({
    queryKey: ['admin-prices'],
    queryFn: () => apiFetch<unknown[]>('/admin/prices', token),
    enabled: Boolean(token),
  });

  return (
    <AdminShell>
      <h2 className="text-2xl font-bold mb-6">Prices</h2>
      {isLoading && <p>Loading...</p>}
      {error && <p className="text-red-600">Failed to load prices</p>}
      <div className="space-y-3">
        {(data ?? []).map((item: any) => (
          <div key={item.id} className="bg-white p-4 rounded shadow flex justify-between">
            <div>
              <p className="font-medium">{item.station?.name}</p>
              <p className="text-sm text-slate-500">
                {item.fuelType?.code}: {item.price} AMD — {item.status}
              </p>
              <p className="text-xs text-slate-400">{item.user?.email}</p>
            </div>
          </div>
        ))}
      </div>
    </AdminShell>
  );
}
