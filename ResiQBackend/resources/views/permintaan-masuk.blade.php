@extends('layouts.app')

@section('title', 'Permintaan Masuk - ResiQ Admin')

@section('content')
    <!-- Page Title & Search Bar -->
    <a href="{{ route('dashboard') }}" class="btn-back">
        <span class="material-symbols-outlined">arrow_back</span>
        Kembali
    </a>

    <div class="page-header-row">
        <div>
            <h2 class="page-title">Permintaan Masuk</h2>
            <p class="page-subtitle">Kelola dan verifikasi permintaan penjemputan sampah</p>
        </div>

        <div class="search-box-group">
            <input type="text" id="searchInput" class="search-input" placeholder="Cari ID, pengguna, atau lokasi...">
            <button class="btn-search" id="searchBtn">
                <span class="material-symbols-outlined">search</span>
                Cari
            </button>
        </div>
    </div>

    <!-- Filter Card -->
    <div class="filter-card">
        <div class="filter-group">
            <span class="filter-label">Menampilkan: {{ $requests->count() }} permintaan baru menunggu verifikasi</span>
        </div>

        <div class="filter-group">
            <span class="filter-label">Tanggal:</span>
            <select class="filter-select" id="dateFilterSelect">
                <option value="semua">Semua Waktu</option>
                <option value="hari_ini">Hari Ini</option>
                <option value="minggu_ini">Minggu Ini</option>
                <option value="bulan_ini">Bulan Ini</option>
            </select>
        </div>
    </div>

    <!-- Requests List -->
    <main class="subpage-list" id="requestsContainer">
        @forelse($requests as $request)
            @php
                $codeId = 'PR' . str_pad($request->id, 3, '0', STR_PAD_LEFT);
                $totalWeight = $request->items->sum('berat_estimasi');
                $categoriesStr = $request->items->map(fn($item) => $item->category->nama_kelas ?? 'Sampah')->unique()->implode(' + ');
            @endphp
            
            <article class="subpage-card strip-blue status-baru" data-card-id="{{ $request->id }}" data-search-text="{{ strtolower($codeId . ' ' . ($request->user->nama ?? '') . ' ' . $request->alamat_teks) }}">
                <div class="card-top-bar">
                    <div class="card-tags">
                        <span class="code-id">{{ $codeId }}</span>
                        
                        <span class="badge-tag badge-baru">Baru</span>
                        <span class="time-ago">
                            <span class="material-symbols-outlined">schedule</span>
                            {{ $request->created_at->diffForHumans() }}
                        </span>
                    </div>
                    
                    <div class="card-actions">
                        <button class="btn-verifikasi" 
                                data-id="{{ $request->id }}"
                                data-code="{{ $codeId }}"
                                data-name="{{ $request->user->nama ?? 'Pengguna' }}"
                                data-address="{{ $request->alamat_teks ?? '-' }}"
                                data-weight="{{ $totalWeight }}"
                                data-items="{{ json_encode($request->items->map(fn($item) => ['name' => $item->category->nama_kelas ?? 'Sampah', 'weight' => $item->berat_estimasi])) }}"
                                data-time-ago="{{ $request->created_at->format('d M Y, H:i') }}"
                                data-date="{{ $request->jadwal ? $request->jadwal->format('Y-m-d') : '' }}"
                                data-slot="{{ $request->jadwal ? $request->jadwal->format('H:i') : '' }}">
                            <span class="material-symbols-outlined">check</span>
                            Verifikasi
                        </button>
                        <form action="{{ route('permintaan.tolak', $request->id) }}" method="POST" style="display:inline;">
                            @csrf
                            <button type="submit" class="btn-tolak">
                                <span class="material-symbols-outlined">close</span>
                                Tolak
                            </button>
                        </form>
                    </div>
                </div>

                <h3 class="customer-name">{{ $request->user->nama ?? 'Pengguna' }}</h3>
                <p class="customer-address">
                    <span class="material-symbols-outlined" style="color: #ef4444;">location_on</span>
                    {{ $request->alamat_teks ?? 'Alamat belum ditentukan' }}
                </p>

                <div class="info-pills">
                    <span class="info-item">
                        <span class="material-symbols-outlined">inventory_2</span>
                        {{ $categoriesStr }}
                    </span>
                    <span class="info-item">
                        <span class="material-symbols-outlined">scale</span>
                        Estimasi {{ $totalWeight }} kg
                    </span>
                    @if($request->petugas)
                        <span class="info-item">
                            <span class="material-symbols-outlined">person</span>
                            Petugas: {{ $request->petugas->nama }}
                        </span>
                    @endif
                </div>
            </article>
        @empty
            <div style="text-align: center; padding: 40px; color: #64748b;">
                <span class="material-symbols-outlined" style="font-size: 48px; margin-bottom: 12px;">inbox</span>
                <p>Tidak ada permintaan penjemputan sampah.</p>
            </div>
        @endforelse
    </main>

    <!-- Verification Modal Overlay -->
    <div id="verificationModalOverlay" class="verification-modal-overlay"></div>

    <!-- Verification Modal Container -->
    <div id="verificationModal" class="verification-modal">
        <div class="modal-header">
            <h3 class="modal-title">VERIFIKASI PERMINTAAN</h3>
            <button class="modal-close" type="button">
                <span class="material-symbols-outlined">close</span>
            </button>
        </div>
        
        <div class="modal-body">
            <!-- Left Column: Customer & Item Details & Checklists -->
            <div class="modal-left-column">
                <!-- User Info -->
                <div class="modal-block-card user-info-card">
                    <img class="user-avatar" id="modalAvatar" src="{{ asset('images/resiq-logo.png') }}" alt="Avatar">
                    <div class="user-meta-details">
                        <div class="user-name" id="modalUserName">Nama Pengguna</div>
                        <div class="user-address">
                            <span class="material-symbols-outlined" style="color: #ef4444; font-size: 14px;">location_on</span>
                            <span class="user-address-text" id="modalAddress">-</span>
                        </div>
                        <div class="user-submit-time" id="modalSubmitTime">Diajukan pada: -</div>
                    </div>
                </div>

                <!-- Detail Item Penjemputan -->
                <div class="modal-block-card">
                    <div class="block-title">Detail Item Penjemputan</div>
                    
                    <div class="waste-images-grid" id="modalItems">
                        <!-- Loaded dynamically by JS -->
                    </div>

                    <div class="weight-display-group" style="margin-top: 12px;">
                        <div class="weight-label">Estimasi Berat</div>
                        <div class="weight-value" id="modalWeight">- kg</div>
                    </div>
                </div>

                <!-- Checklist Verifikasi -->
                <div class="modal-block-card">
                    <div class="block-title">Checklist Verifikasi</div>
                    <div class="checklist-group">
                        <label class="checklist-item">
                            <input type="checkbox">
                            <span>Klaritas Foto Produk</span>
                        </label>
                        <label class="checklist-item">
                            <input type="checkbox">
                            <span>Aksesibilitas Lokasi Penjemputan</span>
                        </label>
                        <label class="checklist-item">
                            <input type="checkbox">
                            <span>Kesesuaian Estimasi Berat</span>
                        </label>
                        <label class="checklist-item">
                            <input type="checkbox">
                            <span>Tanda Keamanan/Bahaya (Safety Flags)</span>
                        </label>
                        <label class="checklist-item">
                            <input type="checkbox">
                            <span>Verifikasi Rating Pengguna</span>
                        </label>
                    </div>
                </div>
            </div>

            <!-- Right Column: Scheduling & Notes -->
            <div class="modal-right-column">
                <form id="verificationForm" method="POST" action="">
                    @csrf
                    <!-- Penjadwalan -->
                    <div class="modal-block-card">
                        <div class="block-title">Penjadwalan</div>
                        
                        <div class="form-input-group">
                            <label>Tanggal Jemput</label>
                            <input type="date" name="tanggal_jemput" required>
                        </div>

                        <div class="form-input-group">
                            <label>Slot Waktu</label>
                            <select name="slot_waktu" required>
                                <option value="Pagi (06:00 - 09:00)">Pagi (06:00 - 09:00)</option>
                                <option value="Siang (10:00 - 13:00)">Siang (10:00 - 13:00)</option>
                                <option value="Sore (14:00 - 17:00)">Sore (14:00 - 17:00)</option>
                            </select>
                        </div>

                        <div class="form-input-group" style="margin-bottom: 0;">
                            <label>Petugas Tersedia</label>
                            <div class="available-petugas-list">
                                @foreach($petugasList as $p)
                                    @php
                                        // Calculate load status label
                                        $loadText = 'Beban Rendah';
                                        if ($p->active_tasks_count > 10) {
                                            $loadText = 'Beban Tinggi';
                                        } elseif ($p->active_tasks_count > 5) {
                                            $loadText = 'Beban Sedang';
                                        }
                                    @endphp
                                    <div class="petugas-select-card">
                                        <input type="radio" name="petugas_id" value="{{ $p->id }}" required>
                                        <div class="petugas-card-info">
                                            <div class="petugas-card-left">
                                                <div class="petugas-name">{{ $p->nama }}</div>
                                            </div>
                                            <div class="petugas-card-right">
                                                <div class="task-count">{{ $p->active_tasks_count }} Tugas</div>
                                                <div class="task-load">{{ $loadText }}</div>
                                            </div>
                                        </div>
                                    </div>
                                @endforeach
                            </div>
                        </div>
                    </div>

                    <!-- Catatan Admin -->
                    <div class="modal-block-card">
                        <div class="block-title">Catatan Admin</div>
                        <textarea class="admin-note-textarea" name="catatan_admin" placeholder="Tambahkan instruksi khusus untuk petugas..."></textarea>
                    </div>
                </form>
            </div>
        </div>

        <div class="modal-footer">
            <form id="rejectForm" method="POST" action="" style="margin: 0;">
                @csrf
                <button type="submit" class="btn-reject-action">Tolak</button>
            </form>
            <button type="submit" form="verificationForm" class="btn-verify-action">
                <span class="material-symbols-outlined">check_circle</span>
                Verifikasi & Jadwal
            </button>
        </div>
    </div>

@endsection
