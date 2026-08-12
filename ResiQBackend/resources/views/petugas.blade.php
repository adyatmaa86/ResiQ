@extends('layouts.app')

@section('title', 'Manajemen Petugas - ResiQ')

@section('content')
    <div class="container">
        <!-- Section Title & Add Action -->
        <div>
            <a href="{{ route('dashboard') }}" class="back-link">
                <svg width="16" height="16" fill="none" stroke="currentColor" viewBox="0 0 24 24" xmlns="http://www.w3.org/2000/svg">
                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M10 19l-7-7m0 0l7-7m-7 7h18"></path>
                </svg>
                Kembali
            </a>
            <div class="page-header-section">
                <div>
                    <h2 class="page-title">Manajemen Petugas</h2>
                    <p class="page-description">Kelola data petugas lapangan, wilayah cakupan, dan performa rating.</p>
                </div>
                <button class="btn-tambah-petugas">
                    <svg width="18" height="18" fill="none" stroke="currentColor" viewBox="0 0 24 24" xmlns="http://www.w3.org/2000/svg">
                        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 6v6m0 0v6m0-6h6m-6 0H6"></path>
                    </svg>
                    Tambah Petugas
                </button>
            </div>
        </div>

        <!-- Filter Options Card -->
        <section class="filter-card">
            <div class="filter-group">
                <span class="filter-label">Status Petugas</span>
                <div class="status-toggle">
                    <button class="toggle-btn active">Semua</button>
                    <button class="toggle-btn">Aktif</button>
                    <button class="toggle-btn">Off</button>
                </div>
            </div>

            <div class="filter-group">
                <span class="filter-label">Urutkan Berdasarkan</span>
                <select class="filter-select filter-urutan">
                    <option value="nama_asc">Nama (A-Z)</option>
                    <option value="rating_desc">Rating Tertinggi</option>
                    <option value="rating_asc">Rating Terendah</option>
                </select>
            </div>

            <div class="filter-group">
                <span class="filter-label">Cari Petugas</span>
                <div class="search-input-wrapper">
                    <svg class="search-icon" width="18" height="18" fill="none" stroke="currentColor" viewBox="0 0 24 24" xmlns="http://www.w3.org/2000/svg">
                        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M21 21l-6-6m2-5a7 7 0 11-14 0 7 7 0 0114 0z"></path>
                    </svg>
                    <input type="text" class="search-input" placeholder="Nama atau ID...">
                </div>
            </div>
        </section>

        <!-- Petugas Data Table -->
        <section class="table-card">
            <table class="petugas-table">
                <thead>
                    <tr>
                        <th style="width: 60px;">No</th>
                        <th>Nama & Identitas</th>
                        <th>Kontak</th>
                        <th>Alamat</th>
                        <th>Rating & Performa</th>
                        <th>Status</th>
                        <th style="width: 120px;">Aksi</th>
                    </tr>
                </thead>
                <tbody>
                    @forelse($petugas as $index => $p)
                        <tr data-id="{{ $p->id }}" data-nama="{{ $p->nama }}" data-surel="{{ $p->surel }}" data-nomor_hp="{{ $p->nomor_hp }}" data-alamat="{{ strtolower($p->alamat) }}" data-jenis_tempat_tinggal="{{ $p->jenis_tempat_tinggal }}" data-status="aktif">
                            <td class="td-no">{{ str_pad($index + 1, 2, '0', STR_PAD_LEFT) }}</td>
                            <td>
                                <div class="user-identity">
                                    <div class="avatar-badge">{{ strtoupper(substr($p->nama, 0, 2)) }}</div>
                                    <div class="identity-details">
                                        <div class="name">{{ $p->nama }}</div>
                                        <div class="meta"><span class="code">PET{{ str_pad($p->id, 3, '0', STR_PAD_LEFT) }}</span></div>
                                    </div>
                                </div>
                            </td>
                            <td>
                                <div class="contact-badge">
                                    <svg width="16" height="16" fill="currentColor" viewBox="0 0 24 24"><path d="M6.62 10.79c1.44 2.83 3.76 5.14 6.59 6.59l2.2-2.2c.27-.27.67-.36 1.02-.24 1.12.37 2.33.57 3.57.57.55 0 1 .45 1 1V20c0 .55-.45 1-1 1-9.39 0-17-7.61-17-17 0-.55.45-1 1-1h3.5c.55 0 1 .45 1 1 0 1.25.2 2.45.57 3.57.11.35.03.74-.25 1.02l-2.2 2.2z"/></svg>
                                    {{ $p->nomor_hp ?? '-' }}
                                </div>
                            </td>
                            <td>
                                <div class="region-tags">
                                    <span class="region-chip">{{ $p->alamat }}</span>
                                </div>
                            </td>
                            <td>
                                <div class="rating-text">-</div>
                            </td>
                            <td>
                                <span class="status-badge aktif">
                                    <span class="status-dot"></span>
                                    Aktif
                                </span>
                            </td>
                            <td>
                                <div class="action-btns">
                                    <button class="btn-icon-action btn-view" title="Detail">
                                        <svg width="18" height="18" fill="none" stroke="currentColor" viewBox="0 0 24 24" xmlns="http://www.w3.org/2000/svg">
                                            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M15 12a3 3 0 11-6 0 3 3 0 016 0z"></path>
                                            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M2.458 12C3.732 7.943 7.523 5 12 5c4.478 0 8.268 2.943 9.542 7-1.274 4.057-5.064 7-9.542 7-4.477 0-8.268-2.943-9.542-7z"></path>
                                        </svg>
                                    </button>
                                    <button class="btn-icon-action btn-edit" title="Edit">
                                        <svg width="18" height="18" fill="none" stroke="currentColor" viewBox="0 0 24 24" xmlns="http://www.w3.org/2000/svg">
                                            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M11 5H6a2 2 0 00-2 2v11a2 2 0 002 2h11a2 2 0 002-2v-5m-1.414-9.414a2 2 0 112.828 2.828L11.828 15H9v-2.828l8.586-8.586z"></path>
                                        </svg>
                                    </button>
                                    <button class="btn-icon-action btn-delete" title="Hapus">
                                        <svg width="18" height="18" fill="none" stroke="currentColor" viewBox="0 0 24 24" xmlns="http://www.w3.org/2000/svg">
                                            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M19 7l-.867 12.142A2 2 0 0116.138 21H7.862a2 2 0 01-1.995-1.858L5 7m5 4v6m4-6v6m1-10V4a1 1 0 00-1-1h-4a1 1 0 00-1 1v3M4 7h16"></path>
                                        </svg>
                                    </button>
                                </div>
                            </td>
                        </tr>
                    @empty
                        <tr>
                            <td colspan="7" style="text-align: center; padding: 2rem; color: #888;">
                                @include('partials.empty-state', ['message' => 'Belum ada data petugas.'])
                            </td>
                        </tr>
                    @endforelse
                </tbody>
            </table>
        </section>

        <!-- Pagination -->
        <div id="paginationContainer" class="pagination-container" style="display: none;"></div>
    </div>

    <!-- Modal Overlay -->
    <div id="modalOverlay" class="modal-overlay"></div>

    <!-- Modal Container -->
    <div id="modalContainer" class="modal-container">
        <div class="modal-header">
            <h3 class="modal-title">Tambah Petugas</h3>
            <button class="modal-close" type="button">
                <svg width="20" height="20" fill="none" stroke="currentColor" viewBox="0 0 24 24" xmlns="http://www.w3.org/2000/svg">
                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M6 18L18 6M6 6l12 12"></path>
                </svg>
            </button>
        </div>
        <form id="modalForm" method="POST" action="{{ route('petugas.store') }}">
            @csrf
            <div class="modal-body">
                <div class="form-group">
                    <label for="nama">Nama</label>
                    <input type="text" id="nama" name="nama" required>
                </div>
                <div class="form-group">
                    <label for="surel">Surel</label>
                    <input type="email" id="surel" name="surel" required>
                </div>
                <div class="form-group">
                    <label for="kata_sandi">Kata Sandi</label>
                    <input type="text" id="kata_sandi" name="kata_sandi" placeholder="Masukkan kata sandi..." required>
                </div>
                <div class="form-group">
                    <label for="nomor_hp">Nomor HP</label>
                    <input type="text" id="nomor_hp" name="nomor_hp" required>
                </div>
                <div class="form-group">
                    <label for="alamat">Alamat</label>
                    <input type="text" id="alamat" name="alamat" required>
                </div>
                <div class="form-group">
                    <label for="jenis_tempat_tinggal">Jenis Tempat Tinggal</label>
                    <select id="jenis_tempat_tinggal" name="jenis_tempat_tinggal" required>
                        <option value="Rumah Tapak">Rumah Tapak</option>
                        <option value="Kos / Kontrakan">Kos / Kontrakan</option>
                        <option value="Apartemen">Apartemen</option>
                        <option value="Lainnya">Lainnya</option>
                    </select>
                </div>
            </div>
            <div class="modal-footer">
                <button type="button" class="btn-cancel">Batal</button>
                <button type="submit" class="btn-submit">Simpan</button>
            </div>
        </form>
    </div>

    <!-- Delete Form (hidden) -->
    <form id="deleteForm" method="POST" style="display: none;">
        @csrf
        @method('DELETE')
    </form>
@endsection
