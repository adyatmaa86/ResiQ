@extends('layouts.app')

@section('title', 'Papan Kendali Admin - ResiQ')

@section('content')
    <!-- Metrics Cards Grid -->
    <section class="metrics-grid">
        <!-- Metric Card 1 -->
        <a href="{{ route('permintaan.masuk') }}" class="metric-card card-blue" style="text-decoration: none;">
            <div class="metric-info">
                <div class="metric-title">Permintaan Baru/Masuk</div>
                <div class="metric-value text-blue">{{ $totalMasuk }}</div>
            </div>
            <div class="metric-icon">
                <img src="{{ asset('images/permintaan-masuk.png') }}" alt="Permintaan Masuk">
            </div>
        </a>

        <!-- Metric Card 2 -->
        <a href="{{ route('sedang.berlangsung') }}" class="metric-card card-orange" style="text-decoration: none;">
            <div class="metric-info">
                <div class="metric-title">Sedang Berlangsung</div>
                <div class="metric-value text-orange">{{ $totalBerlangsung }}</div>
            </div>
            <div class="metric-icon">
                <img src="{{ asset('images/sedang-berlangsung.png') }}" alt="Sedang Berlangsung">
            </div>
        </a>

        <!-- Metric Card 3 -->
        <a href="{{ route('selesai.hari.ini') }}" class="metric-card card-green" style="text-decoration: none;">
            <div class="metric-info">
                <div class="metric-title">Selesai Hari ini</div>
                <div class="metric-value text-green">{{ $totalSelesaiHariIni }}</div>
            </div>
            <div class="metric-icon">
                <img src="{{ asset('images/selesai-hari-ini.png') }}" alt="Selesai Hari ini">
            </div>
        </a>

        <!-- Metric Card 4 -->
        <a href="{{ route('total.sampah') }}" class="metric-card card-purple" style="text-decoration: none;">
            <div class="metric-info">
                <div class="metric-title">Total Sampah</div>
                <div class="metric-value text-purple">{{ number_format($totalSampah, 1, ',', '.') }} kg</div>
            </div>
            <div class="metric-icon">
                <img src="{{ asset('images/total-sampah.png') }}" alt="Total Sampah">
            </div>
        </a>
    </section>

    <!-- Main Dashboard Grid -->
    <main class="dashboard-grid">
        <!-- Left Main Column -->
        <div class="dashboard-column">
            <!-- Permintaan Masuk Panel -->
            <section class="panel-card">
                <div class="panel-header">
                    <h2 class="panel-title">Permintaan Masuk</h2>
                    <a href="{{ route('permintaan.masuk') }}" class="btn-see-all">Lihat Semua</a>
                </div>

                <div class="requests-list">
                    @forelse($requests as $request)
                        <div class="request-item">
                            <div>
                                <div class="request-item-title">PR{{ str_pad($request->id, 3, '0', STR_PAD_LEFT) }} - {{ $request->user->nama ?? 'Pengguna' }}</div>
                                <div class="request-item-address">{{ $request->alamat_teks ?? '-' }}</div>
                                <div class="request-item-time">{{ $request->created_at->format('H.i, d M Y') }}</div>
                            </div>
                            <a href="{{ route('permintaan.masuk') }}" class="btn-aksi" style="text-decoration: none; display: inline-flex; align-items: center; justify-content: center;">Aksi</a>
                        </div>
                    @empty
                        <div class="request-item" style="justify-content: center; color: #888;">
                            Tidak ada permintaan masuk.
                        </div>
                    @endforelse
                </div>
            </section>

            <!-- Grafik Permintaan Minggu ini Panel -->
            <section class="panel-card">
                <div class="panel-header">
                    <div>
                        <h2 class="panel-title">Grafik Permintaan Minggu ini</h2>
                        <div class="chart-subtitle">Total {{ $weeklyGrandTotal }} permintaan</div>
                    </div>
                </div>

                <div class="bar-chart-container">
                    <div class="y-axis-labels">
                        @php
                            $maxVal = max(5, max($weeklyTotals));
                            $step = (int) ceil($maxVal / 4);
                        @endphp
                        <span>{{ $step * 4 }}</span>
                        <span>{{ $step * 3 }}</span>
                        <span>{{ $step * 2 }}</span>
                        <span>{{ $step * 1 }}</span>
                        <span>0</span>
                    </div>
                    <div class="chart-bars-group">
                        @php
                            $days = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];
                        @endphp
                        @for ($i = 0; $i < 7; $i++)
                            <div class="bar-col">
                                <div class="bar-fill" style="height: {{ $heights[$i] }}%;"></div>
                                <span class="bar-label">{{ $days[$i] }}<br>{{ now()->startOfWeek()->addDays($i)->format('j') }}</span>
                            </div>
                        @endfor
                    </div>
                </div>
            </section>

            <section class="panel-card" style="margin-top: 20px;">
                <div class="panel-header">
                    <h2 class="panel-title">Kelola Sistem</h2>
                </div>
                <div style="display: grid; grid-template-columns: 1fr 1fr 1fr; gap: 16px; padding: 8px 0;">
                    <a href="{{ route('waste-categories.index') }}" class="metric-card card-green" style="text-decoration: none; margin: 0; padding: 16px; border: 1.5px solid #2e7d32;">
                        <div class="metric-info">
                            <div class="metric-title" style="color: #2e7d32; font-weight: 700; font-size: 14px;">Tambah Barang</div>
                            <span style="font-size: 11px; color: #4b5563;">Kelola jenis sampah & poin</span>
                        </div>
                        <div class="metric-icon" style="opacity: 0.85;">
                            <span class="material-symbols-outlined" style="font-size: 32px; color: #2e7d32;">library_add</span>
                        </div>
                    </a>

                    <a href="{{ route('rewards.index') }}" class="metric-card card-orange" style="text-decoration: none; margin: 0; padding: 16px; border: 1.5px solid #f59e0b;">
                        <div class="metric-info">
                            <div class="metric-title" style="color: #b45309; font-weight: 700; font-size: 14px;">Program Loyalitas</div>
                            <span style="font-size: 11px; color: #4b5563;">Kelola hadiah & poin reward</span>
                        </div>
                        <div class="metric-icon" style="opacity: 0.85;">
                            <span class="material-symbols-outlined" style="font-size: 32px; color: #f59e0b;">card_giftcard</span>
                        </div>
                    </a>

                    <a href="{{ route('riwayat-penjemputan.index') }}" class="metric-card card-blue" style="text-decoration: none; margin: 0; padding: 16px; border: 1.5px solid #0088ff;">
                        <div class="metric-info">
                            <div class="metric-title" style="color: #0088ff; font-weight: 700; font-size: 14px;">Riwayat Penjemputan</div>
                            <span style="font-size: 11px; color: #4b5563;">Lihat log penjemputan selesai</span>
                        </div>
                        <div class="metric-icon" style="opacity: 0.85;">
                            <span class="material-symbols-outlined" style="font-size: 32px; color: #0088ff;">history</span>
                        </div>
                    </a>
                </div>
            </section>
        </div>

        <!-- Right Column -->
        <div class="dashboard-column">
            <!-- Komposisi Sampah Panel -->
            <section class="panel-card">
                <div class="panel-header">
                    <h2 class="panel-title">Komposisi Sampah</h2>
                </div>

                <div class="composition-wrapper">
                    @php
                        $a = $composition['anorganik'];
                        $b = $a + $composition['organik'];
                        $bb = $b + $composition['b3'];
                        $l = $bb + $composition['lainnya'];
                        $gradient = "conic-gradient(#0088ff 0 {$a}%, #16a34a {$a}% {$b}%, #eab308 {$b}% {$bb}%, #f97316 {$bb}% {$l}%, #f1f5f9 {$l}% 100%)";
                    @endphp
                    <div class="doughnut-chart-container" style="background: {{ $gradient }};"></div>

                    <div class="composition-legend">
                        <div class="legend-item">
                            <span class="legend-color legend-anorganik"></span>
                            <span>Anorganik: {{ $composition['anorganik'] }}%</span>
                        </div>
                        <div class="legend-item">
                            <span class="legend-color legend-organik"></span>
                            <span>Organik: {{ $composition['organik'] }}%</span>
                        </div>
                        <div class="legend-item">
                            <span class="legend-color legend-b3"></span>
                            <span>B3: {{ $composition['b3'] }}%</span>
                        </div>
                        <div class="legend-item">
                            <span class="legend-color legend-lainnya"></span>
                            <span>Lainnya: {{ $composition['lainnya'] }}%</span>
                        </div>
                    </div>
                </div>
            </section>

            <!-- Daftar Petugas Panel -->
            <section class="panel-card">
                <div class="panel-header">
                    <h2 class="panel-title">Daftar Petugas</h2>
                    <a href="{{ route('petugas.index') }}" class="btn-add-petugas">+</a>
                </div>

                <div class="petugas-list">
                    @forelse ($petugasList as $petugas)
                        <div class="petugas-item">
                            <img src="https://ui-avatars.com/api/?name={{ urlencode($petugas->nama) }}&background=2E7D32&color=fff" class="petugas-avatar" alt="{{ $petugas->nama }}">
                            <span class="petugas-name">{{ $petugas->nama }}</span>
                        </div>
                    @empty
                        <div class="petugas-item">
                            <span class="petugas-name" style="color: #888;">Belum ada petugas.</span>
                        </div>
                    @endforelse
                </div>
            </section>

            <!-- Penjemputan Berlangsung Panel -->
            <section class="panel-card">
                <div class="panel-header">
                    <h2 class="panel-title">Penjemputan Berlangsung</h2>
                    <a href="{{ route('sedang.berlangsung') }}" class="btn-see-all">Lihat Semua</a>
                </div>

                <div class="pickup-list">
                    @forelse($ongoingPickups as $pickup)
                        @php
                            $isOtw = $pickup->status === 'dijemput';

                            $cardClass = 'card-tiba';
                            $badgeClass = 'badge-tiba';
                            $badgeText = 'Ditugaskan';

                            if ($isOtw) {
                                $cardClass = 'card-otw';
                                $badgeClass = 'badge-otw';
                                $badgeText = '● Otw';
                            }
                        @endphp
                        <div class="pickup-card {{ $cardClass }}">
                            <div class="pickup-top">
                                <div>
                                    <div class="pickup-driver">{{ $pickup->petugas->nama ?? 'Menunggu Petugas' }}</div>
                                    <div class="pickup-route">
                                        @if($isOtw)
                                            Dalam Perjalanan → {{ $pickup->alamat_teks ?? '-' }}
                                        @else
                                            Sedang Menunggu → {{ $pickup->alamat_teks ?? '-' }}
                                        @endif
                                    </div>
                                </div>
                                <span class="pickup-badge {{ $badgeClass }}">
                                    {{ $badgeText }}
                                </span>
                            </div>
                            <div class="pickup-bottom">
                                <div class="pickup-distance">
                                    <span class="material-symbols-outlined" style="font-size:14px; color:#ef4444;">location_on</span> 
                                    Kode: PR{{ str_pad($pickup->id, 3, '0', STR_PAD_LEFT) }}
                                </div>
                                <div class="pickup-est {{ $isOtw ? 'text-otw' : '' }}">
                                    @if($isOtw)
                                        Dalam Perjalanan
                                    @else
                                        Dijadwalkan
                                    @endif
                                </div>
                            </div>
                        </div>
                    @empty
                        <div style="text-align: center; color: #888; padding: 20px;">
                            Tidak ada aktivitas penjemputan saat ini.
                        </div>
                    @endforelse
                </div>
            </section>
        </div>
    </main>
@endsection
