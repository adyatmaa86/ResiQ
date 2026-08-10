@extends('layouts.app')

@section('title', 'Permintaan Selesai Hari ini - ResiQ Admin')

@section('content')
    <!-- Page Title -->
    <a href="{{ route('dashboard') }}" class="btn-back">
        <span class="material-symbols-outlined">arrow_back</span>
        Kembali
    </a>

    <div class="page-header-row">
        <div>
            <h2 class="page-title">Permintaan Selesai Hari ini</h2>
            <p class="page-subtitle">penjemputan sampah sudah selesai di lakukan oleh petugas</p>
        </div>
    </div>

    <!-- Filter Card -->
    <div class="filter-card">
        <div class="filter-group">
            <span class="filter-label">Tampilkan:</span>
            <button class="pill-btn pill-green-soft-active">Semua Proses ({{ $totalSelesai }})</button>
        </div>

        <div class="filter-group">
            <select class="filter-select">
                <option value="semua">Semua Wilayah</option>
                <option value="malang">Malang</option>
                <option value="surabaya">Surabaya</option>
            </select>
            <button class="btn-filter-lanjut">
                <span class="material-symbols-outlined">tune</span>
                Filter Lanjut
            </button>
        </div>
    </div>

    <!-- Completed Requests List -->
    <main class="subpage-list">
        @forelse ($pickups as $pickup)
            <article class="subpage-card strip-green card-bg-green">
                <div class="card-top-bar">
                    <div class="card-tags">
                        <span class="code-id">PR{{ str_pad($pickup->id, 3, '0', STR_PAD_LEFT) }}</span>
                        <span class="badge-tag badge-selesai-pill">
                            <span class="material-symbols-outlined" style="font-size: 14px;">check_circle</span>
                            Selesai
                        </span>
                    </div>
                    <div class="card-actions">
                        <button class="btn-outline">
                            <span class="material-symbols-outlined">description</span>
                            Detail
                        </button>
                    </div>
                </div>

                <h3 class="customer-name">{{ $pickup->user->nama ?? 'Pengguna' }}</h3>
                <p class="customer-address">
                    <span class="material-symbols-outlined" style="color: #ef4444;">location_on</span>
                    {{ $pickup->alamat_teks ?? '-' }}
                </p>

                <div class="info-pills">
                    <span class="info-item">
                        <span class="material-symbols-outlined">inventory_2</span>
                        {{ $pickup->kategoriLabel }}
                    </span>
                    <span class="info-item">
                        <span class="material-symbols-outlined">scale</span>
                        {{ number_format($pickup->totalBerat, 2, ',', '.') }} kg
                    </span>
                    <span class="info-item">
                        <span class="material-symbols-outlined">person</span>
                        Petugas: {{ $pickup->petugas->nama ?? '-' }}
                    </span>
                </div>
            </article>
        @empty
            <article class="subpage-card">
                <div style="text-align: center; color: #888; padding: 20px;">
                    Belum ada penjemputan yang selesai hari ini.
                </div>
            </article>
        @endforelse
    </main>

    <!-- Pagination -->
    {{ $pickups->links('partials.pagination') }}
@endsection