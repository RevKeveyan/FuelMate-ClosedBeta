'use client';

import { useQuery } from '@tanstack/react-query';
import { AdminShell } from '@/components/admin-shell';
import { apiFetch } from '@/lib/api';

export default function ReviewsPage() {
  const token = typeof window !== 'undefined' ? localStorage.getItem('accessToken') ?? undefined : undefined;

  const { data, isLoading, error } = useQuery({
    queryKey: ['admin-reviews'],
    queryFn: () => apiFetch<unknown[]>('/admin/reviews', token),
    enabled: Boolean(token),
  });

  return (
    <AdminShell>
      <h2 className="text-2xl font-bold mb-6">Reviews</h2>
      {isLoading && <p>Loading...</p>}
      {error && <p className="text-red-600">Failed to load reviews</p>}
      <div className="space-y-3">
        {(data ?? []).map((item: any) => (
          <div key={item.id} className="bg-white p-4 rounded shadow">
            <p className="font-medium">{item.station?.name}</p>
            <p className="text-sm text-slate-500">
              {item.user?.displayName ?? item.user?.email} — {item.overall}/5
            </p>
            {item.text && <p className="mt-2">{item.text}</p>}
          </div>
        ))}
      </div>
    </AdminShell>
  );
}
