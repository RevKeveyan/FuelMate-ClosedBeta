'use client';

import { useQuery } from '@tanstack/react-query';
import { AdminShell } from '@/components/admin-shell';
import { apiFetch } from '@/lib/api';

export default function AnalyticsPage() {
  const token = typeof window !== 'undefined' ? localStorage.getItem('accessToken') ?? undefined : undefined;
  const { data } = useQuery({
    queryKey: ['analytics'],
    queryFn: () => apiFetch<Record<string, number>>('/admin/analytics/dashboard', token),
    enabled: Boolean(token),
  });

  return (
    <AdminShell>
      <h2 className="text-2xl font-bold mb-6">Analytics</h2>
      {data && (
        <div className="grid grid-cols-2 gap-4">
          {Object.entries(data).map(([k, v]) => (
            <div key={k} className="bg-white p-4 rounded shadow">
              <p className="text-sm text-slate-500">{k}</p>
              <p className="text-xl font-bold">{v}</p>
            </div>
          ))}
        </div>
      )}
    </AdminShell>
  );
}
