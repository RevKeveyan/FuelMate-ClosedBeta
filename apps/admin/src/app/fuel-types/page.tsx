'use client';

import { useState } from 'react';
import { useQuery, useQueryClient } from '@tanstack/react-query';
import { AdminShell } from '@/components/admin-shell';
import { apiFetch } from '@/lib/api';

export default function FuelTypesPage() {
  const token = typeof window !== 'undefined' ? localStorage.getItem('accessToken') ?? undefined : undefined;
  const queryClient = useQueryClient();
  const [code, setCode] = useState('');
  const [nameEn, setNameEn] = useState('');
  const [error, setError] = useState('');

  const { data } = useQuery({
    queryKey: ['fuel-types'],
    queryFn: () => apiFetch<unknown[]>('/fuel-types'),
  });

  async function handleCreate(e: React.FormEvent) {
    e.preventDefault();
    setError('');
    try {
      await apiFetch('/admin/fuel-types', token, {
        method: 'POST',
        body: JSON.stringify({
          code,
          nameRu: nameEn,
          nameEn,
          nameHy: nameEn,
        }),
      });
      setCode('');
      setNameEn('');
      queryClient.invalidateQueries({ queryKey: ['fuel-types'] });
    } catch {
      setError('Failed to create fuel type');
    }
  }

  return (
    <AdminShell>
      <h2 className="text-2xl font-bold mb-6">Fuel Types</h2>
      <form onSubmit={handleCreate} className="mb-6 flex gap-2 items-end">
        <input
          className="border rounded px-3 py-2"
          placeholder="Code"
          value={code}
          onChange={(e) => setCode(e.target.value)}
          required
        />
        <input
          className="border rounded px-3 py-2"
          placeholder="Name (EN)"
          value={nameEn}
          onChange={(e) => setNameEn(e.target.value)}
          required
        />
        <button type="submit" className="px-4 py-2 bg-emerald-600 text-white rounded">
          Create
        </button>
      </form>
      {error && <p className="text-red-600 mb-4">{error}</p>}
      <div className="grid gap-2">
        {(data ?? []).map((ft: any) => (
          <div key={ft.id} className="bg-white p-3 rounded shadow">
            <span className="font-medium">{ft.code}</span> — {ft.nameEn}
          </div>
        ))}
      </div>
    </AdminShell>
  );
}
