'use client';

import { useQuery } from '@tanstack/react-query';
import { AdminShell } from '@/components/admin-shell';
import { apiFetch } from '@/lib/api';

export default function NotificationsPage() {
  const token = typeof window !== 'undefined' ? localStorage.getItem('accessToken') ?? undefined : undefined;

  const { data, isLoading, error } = useQuery({
    queryKey: ['admin-notifications'],
    queryFn: () => apiFetch<unknown[]>('/admin/notifications/logs', token),
    enabled: Boolean(token),
  });

  return (
    <AdminShell>
      <h2 className="text-2xl font-bold mb-6">Notifications</h2>
      {isLoading && <p>Loading...</p>}
      {error && <p className="text-red-600">Failed to load notification logs</p>}
      <div className="space-y-3">
        {(data ?? []).map((item: any) => (
          <div key={item.id} className="bg-white p-4 rounded shadow">
            <p className="font-medium">{item.title}</p>
            <p className="text-sm text-slate-500">
              {item.user?.email} | {item.type} | {new Date(item.sentAt).toLocaleString()}
            </p>
            <p className="mt-1">{item.body}</p>
          </div>
        ))}
      </div>
    </AdminShell>
  );
}
