'use client';

import { useQuery } from '@tanstack/react-query';
import { AdminShell } from '@/components/admin-shell';
import { apiFetch } from '@/lib/api';

export default function AchievementsPage() {
  const token = typeof window !== 'undefined' ? localStorage.getItem('accessToken') ?? undefined : undefined;

  const { data, isLoading, error } = useQuery({
    queryKey: ['admin-achievements'],
    queryFn: () => apiFetch<unknown[]>('/admin/achievements', token),
    enabled: Boolean(token),
  });

  return (
    <AdminShell>
      <h2 className="text-2xl font-bold mb-6">Achievements</h2>
      {isLoading && <p>Loading...</p>}
      {error && <p className="text-red-600">Failed to load achievements</p>}
      <div className="space-y-3">
        {(data ?? []).map((item: any) => (
          <div key={item.id} className="bg-white p-4 rounded shadow">
            <p className="font-medium">{item.titleEn}</p>
            <p className="text-sm text-slate-500">{item.descriptionEn}</p>
            <p className="text-xs text-slate-400 mt-1">Unlocked by {item.users?.length ?? 0} users</p>
          </div>
        ))}
      </div>
    </AdminShell>
  );
}
