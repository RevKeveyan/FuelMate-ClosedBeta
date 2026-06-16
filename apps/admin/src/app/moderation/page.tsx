'use client';

import { useQuery } from '@tanstack/react-query';
import { AdminShell } from '@/components/admin-shell';
import { apiFetch } from '@/lib/api';

export default function ModerationPage() {
  const token = typeof window !== 'undefined' ? localStorage.getItem('accessToken') ?? undefined : undefined;

  const { data, refetch } = useQuery({
    queryKey: ['moderation'],
    queryFn: () => apiFetch<unknown[]>('/moderation/prices', token),
    enabled: Boolean(token),
  });

  async function approve(id: string) {
    await apiFetch(`/moderation/prices/${id}/approve`, token, { method: 'POST' });
    refetch();
  }

  async function reject(id: string) {
    await apiFetch(`/moderation/prices/${id}/reject`, token, {
      method: 'POST',
      body: JSON.stringify({ reason: 'Invalid price' }),
    });
    refetch();
  }

  return (
    <AdminShell>
      <h2 className="text-2xl font-bold mb-6">Price Moderation</h2>
      <div className="space-y-3">
        {(data ?? []).map((item: any) => (
          <div key={item.id} className="bg-white p-4 rounded shadow flex justify-between items-center">
            <div>
              <p className="font-medium">{item.station?.name}</p>
              <p className="text-sm text-slate-500">{item.fuelType?.code}: {item.price} AMD</p>
            </div>
            <div className="space-x-2">
              <button onClick={() => approve(item.id)} className="px-3 py-1 bg-emerald-600 text-white rounded">Approve</button>
              <button onClick={() => reject(item.id)} className="px-3 py-1 bg-red-600 text-white rounded">Reject</button>
            </div>
          </div>
        ))}
      </div>
    </AdminShell>
  );
}
