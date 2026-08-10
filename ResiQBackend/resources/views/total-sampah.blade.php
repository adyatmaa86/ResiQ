@extends('layouts.app')

@section('title', 'Total Sampah - ResiQ Admin')

@section('content')
    <!-- Page Title -->
    <a href="{{ route('dashboard') }}" class="btn-back">
        <span class="material-symbols-outlined">arrow_back</span>
        Kembali
    </a>

    <div class="page-header-row">
        <div>
            <h2 class="page-title">Total Sampah</h2>
            <p class="page-subtitle">Rekapitulasi total sampah yang dikelola ResiQ</p>
        </div>
    </div>

    <!-- Filter Card -->
    <div class="filter-card">
        <div class="filter-group">
            <span class="filter-label">Tampilkan:</span>
            <button class="pill-btn pill-purple-active">Seluruh Riwayat</button>
        </div>

        <div class="filter-group">
            <select class="filter-select">
                <option value="semua">Semua Wilayah</option>
                <option value="malang">Malang</option>
                <option value="surabaya">Surabaya</option>
            </select>
        </div>
    </div>

    <!-- Summary Cards -->
    <section class="metrics-grid">
        <div class="metric-card card-purple">
            <div class="metric-info">
                <div class="metric-title">Total Terkumpul</div>
                <div class="metric-value text-purple">{{ number_format($totalTerkumpul, 0, ',', '.') }} kg</div>
            </div>
            <div class="metric-icon">
                <img src="{{ asset('images/total-sampah.png') }}" alt="Total Sampah">
            </div>
        </div>

        <div class="metric-card card-blue">
            <div class="metric-info">
                <div class="metric-title">Sampah Organik</div>
                <div class="metric-value text-blue">{{ number_format($totalOrganik, 0, ',', '.') }} kg</div>
            </div>
            <div class="metric-icon">
                <img src="{{ asset('images/selesai-hari-ini.png') }}" alt="Organik">
            </div>
        </div>

        <div class="metric-card card-green">
            <div class="metric-info">
                <div class="metric-title">Sampah Anorganik</div>
                <div class="metric-value text-green">{{ number_format($totalAnorganik, 0, ',', '.') }} kg</div>
            </div>
            <div class="metric-icon">
                <img src="{{ asset('images/permintaan-masuk.png') }}" alt="Anorganik">
            </div>
        </div>

        <div class="metric-card card-orange">
            <div class="metric-info">
                <div class="metric-title">Sampah B3</div>
                <div class="metric-value text-orange">{{ number_format($totalB3, 0, ',', '.') }} kg</div>
            </div>
            <div class="metric-icon">
                <img src="{{ asset('images/sedang-berlangsung.png') }}" alt="B3">
            </div>
        </div>
    </section>

    <!-- Waste Composition List -->
    <main class="subpage-list">
        @forelse ($pickups as $pick)
            <article class="subpage-card strip-purple">
                <div class="card-top-bar">
                    <div class="card-tags">
                        <span class="code-id">PR{{ str_pad($pick->id, 3, '0', STR_PAD_LEFT) }}</span>
                        <span class="badge-tag badge-baru">
                            <span class="material-symbols-outlined" style="font-size: 14px;">inventory_2</span>
                            {{ $pick->kategoriLabel }}
                        </span>
                    </div>
                    <div class="card-actions">
                        <button class="btn-outline">
                            <span class="material-symbols-outlined">description</span>
                            Detail
                        </button>
                    </div>
                </div>

                <h3 class="customer-name">Penjemputan: PR{{ str_pad($pick->id, 3, '0', STR_PAD_LEFT) }} - {{ $pick->user->nama ?? 'Pengguna' }}</h3>
                <p class="customer-address">
                    <span class="material-symbols-outlined" style="color: #ef4444;">location_on</span>
                    {{ $pick->alamat_teks ?? '-' }}
                </p>

                <div class="info-pills">
                    <span class="info-item">
                        <span class="material-symbols-outlined">scale</span>
                        Berat: {{ number_format($pick->totalBerat, 2, ',', '.') }} kg
                    </span>
                    <span class="info-item">
                        <span class="material-symbols-outlined">recycling</span>
                        Didaur ulang
                    </span>
                    <span class="info-item">
                        <span class="material-symbols-outlined">event</span>
                        {{ $pick->tanggalSelesai }}
                    </span>
                </div>
            </article>
        @empty
            <article class="subpage-card">
                <div style="text-align: center; color: #888; padding: 20px;">
                    Belum ada sampah yang tercatat.
                </div>
            </article>
        @endforelse
    </main>

    <!-- Pagination -->
    {{ $pickups->links('partials.pagination') }}
@endsection