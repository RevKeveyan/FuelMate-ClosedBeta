'use client';

import { useQuery } from '@tanstack/react-query';
import { AdminShell } from '@/components/admin-shell';
import { apiFetch } from '@/lib/api';

export default function DashboardPage() {
  const token = typeof window !== 'undefined' ? localStorage.getItem('accessToken') ?? undefined : undefined;

  const { data, isLoading, error } = useQuery({
    queryKey: ['dashboard'],
    queryFn: () => apiFetch<Record<string, number>>('/admin/dashboard', token),
    enabled: Boolean(token),
  });

  return (
    <AdminShell>
      <h2 className="text-2xl font-bold mb-6">Dashboard</h2>
      {isLoading && <p>Loading...</p>}
      {error && <p className="text-red-600">Failed to load dashboard</p>}
      {data && (
        <div className="grid grid-cols-2 md:grid-cols-5 gap-4">
          {Object.entries(data).map(([key, value]) => (
            <div key={key} className="bg-white rounded-lg p-4 shadow">
              <p className="text-sm text-slate-500">{key}</p>
              <p className="text-2xl font-bold">{value}</p>
            </div>
          ))}
        </div>
      )}
    </AdminShell>
  );
}
