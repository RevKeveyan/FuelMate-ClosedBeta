'use client';

import { useQuery } from '@tanstack/react-query';
import { AdminShell } from '@/components/admin-shell';
import { apiFetch } from '@/lib/api';

export default function BannersPage() {
  const token = typeof window !== 'undefined' ? localStorage.getItem('accessToken') ?? undefined : undefined;

  const { data, isLoading, error } = useQuery({
    queryKey: ['admin-banners'],
    queryFn: () => apiFetch<{ totalClicks: number }>('/admin/banners/analytics', token),
    enabled: Boolean(token),
  });

  return (
    <AdminShell>
      <h2 className="text-2xl font-bold mb-6">Banners</h2>
      {isLoading && <p>Loading...</p>}
      {error && <p className="text-red-600">Failed to load banner analytics</p>}
      {data && (
        <div className="bg-white rounded-lg p-6 shadow">
          <p className="text-sm text-slate-500">Total banner clicks</p>
          <p className="text-3xl font-bold">{data.totalClicks}</p>
        </div>
      )}
    </AdminShell>
  );
}
