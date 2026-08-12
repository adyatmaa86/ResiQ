@extends('layouts.app')

@section('title', 'Riwayat Penjemputan - ResiQ Admin')

@section('content')
    <!-- Page Title -->
    <a href="{{ route('dashboard') }}" class="btn-back">
        <span class="material-symbols-outlined">arrow_back</span>
        Kembali
    </a>

    <div class="page-header-row">
        <div>
            <h2 class="page-title">Riwayat Penjemputan</h2>
            <p class="page-subtitle">Seluruh log riwayat penjemputan sampah yang telah selesai atau dibatalkan.</p>
        </div>
    </div>

    @if (session('success'))
        <div class="flash-alert flash-alert-success">
            <span class="material-symbols-outlined">check_circle</span>
            {{ session('success') }}
        </div>
    @endif

    @if (session('error'))
        <div class="flash-alert flash-alert-error">
            <span class="material-symbols-outlined">error</span>
            {{ session('error') }}
        </div>
    @endif

    <!-- Filter Card -->
    <div class="filter-card" style="margin-bottom: 24px;">
        <form method="GET" action="{{ route('riwayat-penjemputan.index') }}" style="display: flex; width: 100%; gap: 12px; align-items: center; flex-wrap: wrap;">
            <div style="position: relative; flex: 1; min-width: 250px;">
                <input type="text" name="q" value="{{ $search }}" class="filter-select" placeholder="Cari Pelanggan atau Alamat..." style="width: 100%; padding-left: 36px;">
                <span class="material-symbols-outlined" style="position: absolute; left: 10px; top: 50%; transform: translateY(-50%); color: #888;">search</span>
            </div>

            <div>
                <select name="status" class="filter-select">
                    <option value="all" {{ $statusFilter === 'all' ? 'selected' : '' }}>Semua Status</option>
                    <option value="selesai" {{ $statusFilter === 'selesai' ? 'selected' : '' }}>Selesai</option>
                    <option value="dibatalkan" {{ $statusFilter === 'dibatalkan' ? 'selected' : '' }}>Dibatalkan</option>
                </select>
            </div>

            <button type="submit" class="btn-filter-lanjut" style="background-color: #2e7d32; color: white;">Cari & Filter</button>
        </form>
    </div>

    <!-- List -->
    <main class="subpage-list">
        @forelse ($pickups as $pickup)
            @php
                $isSelesai = $pickup->status === 'selesai';
                $isDitolak = is_null($pickup->petugas_id);
                $stripColor = $isSelesai ? 'strip-green' : 'strip-red';
                $badgeClass = $isSelesai ? 'badge-selesai-pill' : 'badge-dibatalkan-pill';
                $badgeIcon = $isSelesai ? 'check_circle' : ($isDitolak ? 'block' : 'cancel');
                $badgeText = $isSelesai ? 'Selesai' : ($isDitolak ? 'Ditolak' : 'Dibatalkan');
                
                // Calculate weight & categories
                $totalBerat = 0;
                $kategori = [];
                foreach ($pickup->items as $item) {
                    $totalBerat += $item->berat_aktual ?? $item->berat_estimasi ?? 0;
                    if ($item->category && !in_array($item->category->nama_kelas, $kategori, true)) {
                        $kategori[] = $item->category->nama_kelas;
                    }
                }
                $kategoriLabel = count($kategori) ? implode(' + ', $kategori) : 'Umum';
            @endphp
            <article class="subpage-card {{ $stripColor }}" style="background: white; border-radius: 16px; border: 1px solid #e2e8f0; margin-bottom: 16px; padding: 20px;">
                <div class="card-top-bar" style="display: flex; justify-content: space-between; align-items: center; margin-bottom: 12px;">
                    <div class="card-tags" style="display: flex; gap: 8px; align-items: center;">
                        <span class="code-id" style="font-weight: 700; color: #1e293b;">PR{{ str_pad($pickup->id, 3, '0', STR_PAD_LEFT) }}</span>
                        <span class="badge-tag {{ $badgeClass }}">
                            <span class="material-symbols-outlined" style="font-size: 14px;">{{ $badgeIcon }}</span>
                            {{ $badgeText }}
                        </span>
                        <span class="time-ago" style="color: #64748b; font-size: 12px; display: inline-flex; align-items: center; gap: 4px;">
                            <span class="material-symbols-outlined" style="font-size: 14px;">calendar_month</span>
                            {{ $pickup->updated_at->format('d M Y, H:i') }}
                        </span>
                    </div>

                    <button type="button" class="btn-icon-action btn-delete" title="Hapus riwayat" aria-label="Hapus riwayat"
                        data-id="{{ $pickup->id }}"
                        data-nama="{{ $pickup->user->nama ?? 'Pengguna' }}"
                        data-action="{{ route('riwayat-penjemputan.destroy', $pickup->id) }}">
                        <span class="material-symbols-outlined" style="font-size: 20px;">delete</span>
                    </button>
                </div>

                <h3 class="customer-name" style="font-size: 16px; font-weight: 700; color: #1e293b; margin: 0 0 4px 0;">{{ $pickup->user->nama ?? 'Pengguna' }}</h3>
                <p class="customer-address" style="color: #64748b; font-size: 13px; margin: 0 0 16px 0; display: flex; align-items: center; gap: 4px;">
                    <span class="material-symbols-outlined" style="color: #ef4444; font-size: 16px;">location_on</span>
                    {{ $pickup->alamat_teks ?? '-' }}
                </p>

                <div class="info-pills" style="display: flex; flex-wrap: wrap; gap: 12px; font-size: 13px; color: #334155; border-top: 1px solid #f1f5f9; padding-top: 12px;">
                    <span class="info-item" style="display: inline-flex; align-items: center; gap: 4px;">
                        <span class="material-symbols-outlined" style="font-size: 16px; color: #2e7d32;">inventory_2</span>
                        {{ $kategoriLabel }}
                    </span>
                    <span class="info-item" style="display: inline-flex; align-items: center; gap: 4px;">
                        <span class="material-symbols-outlined" style="font-size: 16px; color: #2e7d32;">scale</span>
                        Berat: {{ number_format($totalBerat, 2, ',', '.') }} kg
                    </span>
                    <span class="info-item" style="display: inline-flex; align-items: center; gap: 4px;">
                        <span class="material-symbols-outlined" style="font-size: 16px; color: #2e7d32;">person</span>
                        Petugas: {{ $pickup->petugas->nama ?? '-' }}
                    </span>
                </div>
            </article>
        @empty
            <article class="subpage-card" style="background: white; border-radius: 16px; border: 1px solid #e2e8f0;">
                @include('partials.empty-state', ['message' => 'Tidak ada riwayat penjemputan yang sesuai filter.'])
            </article>
        @endforelse
    </main>

    <!-- Pagination -->
    <div style="margin-top: 24px;">
        {{ $pickups->links('partials.pagination') }}
    </div>

    <form id="deleteRiwayatForm" method="POST" action="" style="display: none;">
        @csrf
        @method('DELETE')
    </form>
@endsection
