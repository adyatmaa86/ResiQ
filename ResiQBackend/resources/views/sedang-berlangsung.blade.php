@extends('layouts.app')

@section('title', 'Permintaan Sedang Berlangsung - ResiQ Admin')

@section('content')
    <!-- Page Title -->
    <a href="{{ route('dashboard') }}" class="btn-back">
        <span class="material-symbols-outlined">arrow_back</span>
        Kembali
    </a>

    <div class="page-header-row">
        <div>
            <h2 class="page-title">Permintaan Sedang Berlangsung</h2>
            <p class="page-subtitle">Pantau proses penjemputan limbah yang sedang dilakukan oleh petugas lapangan secara real-time.</p>
        </div>
    </div>

    <!-- Filter Card -->
    <div class="filter-card">
        <div class="filter-group">
            <span class="filter-label">Tampilkan:</span>
            <button class="pill-btn pill-orange-active">Semua Proses ({{ $totalProses }})</button>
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

    <!-- Process List -->
    <main class="subpage-list">
        @forelse ($pickups as $pickup)
            @php
                $isDijemput = $pickup->status === 'dijemput';
                $badgeClass = $isDijemput ? 'badge-dijalankan-orange' : 'badge-proses-orange';
                $badgeIcon = $isDijemput ? 'local_shipping' : 'sync';
                $badgeText = $isDijemput ? 'DIJALANKAN' : 'DITUGASKAN';
                $progressWidth = $isDijemput ? 75 : 30;
                $truckText = $isDijemput ? 'PROSES PENJEMPUTAN' : 'MENUJU LOKASI';
            @endphp
            <article class="subpage-card strip-orange">
                <div class="subpage-split-card">
                    <!-- Left Info -->
                    <div style="flex: 1;">
                        <div class="card-top-bar" style="margin-bottom: 8px;">
                            <div class="card-tags">
                                <span class="code-id">PR{{ str_pad($pickup->id, 3, '0', STR_PAD_LEFT) }}</span>
                                <span class="badge-tag {{ $badgeClass }}">
                                    <span class="material-symbols-outlined" style="font-size: 14px;">{{ $badgeIcon }}</span>
                                    {{ $badgeText }}
                                </span>
                                <span class="time-ago">
                                    <span class="material-symbols-outlined">schedule</span>
                                    Dimulai {{ $pickup->updated_at->diffForHumans(['parts' => 1]) }}
                                </span>
                            </div>
                            <button class="icon-btn" title="Pesan">
                                <span class="material-symbols-outlined" style="color: #00b14f;">chat</span>
                            </button>
                        </div>

                        <h3 class="customer-name">{{ $pickup->user->nama ?? 'Pengguna' }}</h3>
                        <p class="customer-address">
                            <span class="material-symbols-outlined" style="color: #ef4444;">location_on</span>
                            {{ $pickup->alamat_teks ?? '-' }}
                        </p>

                        <div class="info-pills">
                            @foreach ($pickup->kategoriLabel as $kategori)
                                <span class="pill-btn pill-grey">{{ $kategori }}</span>
                            @endforeach
                            <span class="pill-btn pill-grey">Est. {{ number_format($pickup->totalEstimasi, 0, ',', '.') }} kg</span>
                        </div>
                    </div>

                    <!-- Right Driver Box -->
                    <div class="driver-task-box">
                        <div class="task-header">PETUGAS BERTUGAS</div>
                        <div class="driver-name-jobs">{{ $pickup->petugas->nama ?? 'Menunggu Petugas' }}
                            @if($pickup->petugas)
                                <span class="driver-jobs-count">({{ $jobCounts[$pickup->petugas_id] ?? 0 }} Jobs)</span>
                            @endif
                        </div>

                        <div class="progress-truck-group">
                            <div class="progress-track">
                                <div class="progress-fill" style="width: {{ $progressWidth }}%;"></div>
                            </div>
                            <div class="truck-status">
                                <img src="{{ asset('images/sedang-berlangsung.png') }}" class="truck-icon-img" alt="Truck">
                                {{ $truckText }}
                            </div>
                        </div>
                    </div>
                </div>
            </article>
        @empty
            <div class="subpage-card">
                <div style="text-align: center; color: #888; padding: 20px;">
                    Tidak ada penjemputan yang sedang berlangsung.
                </div>
            </div>
        @endforelse
    </main>

    <!-- Pagination -->
    {{ $pickups->links('partials.pagination') }}
@endsection