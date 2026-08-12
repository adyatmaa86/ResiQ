@extends('layouts.app')

@section('title', 'Program Loyalitas - ResiQ Admin')

@section('content')
    <!-- Page Title -->
    <a href="{{ route('dashboard') }}" class="btn-back">
        <span class="material-symbols-outlined">arrow_back</span>
        Kembali
    </a>

    <div class="page-header-row">
        <div>
            <h2 class="page-title">Program Loyalitas</h2>
            <p class="page-subtitle">Kelola hadiah & reward poin untuk pengguna</p>
        </div>
        <div>
            <button class="btn-add-reward">
                <span class="material-symbols-outlined">add</span>
                Tambah Hadiah
            </button>
        </div>
    </div>

    <!-- Search bar -->
    <div class="filter-card" style="margin-bottom: 24px;">
        <form method="GET" action="{{ route('rewards.index') }}" style="display: flex; width: 100%; gap: 12px; align-items: center;">
            <div style="position: relative; flex: 1;">
                <input type="text" name="q" value="{{ $search }}" class="filter-select" placeholder="Cari hadiah..." style="width: 100%; padding-left: 36px;">
                <span class="material-symbols-outlined" style="position: absolute; left: 10px; top: 50%; transform: translateY(-50%); color: #888;">search</span>
            </div>
            <button type="submit" class="btn-filter-lanjut" style="background-color: #2e7d32; color: white;">Cari</button>
        </form>
    </div>

    <!-- Table List -->
    <main class="table-container">
        <table class="waste-table">
            <thead>
                <tr>
                    <th>NAMA HADIAH</th>
                    <th>KATEGORI</th>
                    <th>MITRA</th>
                    <th style="text-align:center;">BIAYA POIN</th>
                    <th style="text-align:center;">STOK</th>
                    <th style="text-align: center;">AKSI</th>
                </tr>
            </thead>
            <tbody>
                @forelse ($rewards as $reward)
                    <tr>
                        <td>
                            <div class="waste-name-cell">
                                @if($reward->foto)
                                    <img src="{{ Storage::disk('public')->url($reward->foto) }}" class="waste-thumb-img" alt="{{ $reward->nama }}">
                                @else
                                    <div class="waste-avatar-placeholder" style="background: linear-gradient(135deg,#f59e0b,#d97706);">
                                        {{ mb_substr($reward->nama, 0, 2) }}
                                    </div>
                                @endif
                                <div>
                                    <strong>{{ $reward->nama }}</strong>
                                    <div style="font-size:11px;color:#64748b;">{{ \Illuminate\Support\Str::limit($reward->deskripsi, 40) }}</div>
                                </div>
                            </div>
                        </td>
                        <td>
                            @php
                                $kategoriColors = ['Sembako' => '#16a34a', 'Voucher' => '#0088ff', 'Perabot' => '#7c3aed'];
                                $warna = $kategoriColors[$reward->kategori] ?? '#64748b';
                            @endphp
                            <span style="background:{{ $warna }}1a; color:{{ $warna }}; padding:4px 10px; border-radius:20px; font-size:11px; font-weight:700;">
                                {{ $reward->kategori }}
                            </span>
                        </td>
                        <td>{{ $reward->mitra ?? '-' }}</td>
                        <td style="text-align:center; color:#f59e0b; font-weight:700;">{{ number_format($reward->biaya_poin) }} Poin</td>
                        <td style="text-align:center; font-weight:600;">{{ $reward->stok }}</td>
                        <td style="text-align: center;">
                            <div class="action-buttons-cell">
                                <button data-id="{{ $reward->id }}" class="action-icon-btn btn-view-reward" title="Lihat Detail">
                                    <svg width="18" height="18" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M15 12a3 3 0 11-6 0 3 3 0 016 0z"></path>
                                        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M2.458 12C3.732 7.943 7.523 5 12 5c4.478 0 8.268 2.943 9.542 7-1.274 4.057-5.064 7-9.542 7-4.477 0-8.268-2.943-9.542-7z"></path>
                                    </svg>
                                </button>
                                <button data-id="{{ $reward->id }}" class="action-icon-btn btn-edit-reward" title="Edit">
                                    <svg width="18" height="18" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M11 5H6a2 2 0 00-2 2v11a2 2 0 002 2h11a2 2 0 002-2v-5m-1.414-9.414a2 2 0 112.828 2.828L11.828 15H9v-2.828l8.586-8.586z"></path>
                                    </svg>
                                </button>
                                <form id="delete-reward-{{ $reward->id }}" method="POST" action="{{ route('rewards.destroy', $reward->id) }}" style="display:inline;">
                                    @csrf
                                    @method('DELETE')
                                    <button type="button" data-id="{{ $reward->id }}" data-nama="{{ $reward->nama }}" class="action-icon-btn btn-delete-reward" title="Hapus">
                                        <svg width="18" height="18" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M19 7l-.867 12.142A2 2 0 0116.138 21H7.862a2 2 0 01-1.995-1.858L5 7m5 4v6m4-6v6m1-10V4a1 1 0 00-1-1h-4a1 1 0 00-1 1v3M4 7h16"></path>
                                        </svg>
                                    </button>
                                </form>
                            </div>
                        </td>
                    </tr>
                @empty
                    <tr>
                        <td colspan="6" style="text-align: center; color: #888; padding: 40px;">
                            @include('partials.empty-state', ['message' => 'Belum ada hadiah terdaftar.'])
                        </td>
                    </tr>
                @endforelse
            </tbody>
        </table>
    </main>

    <!-- Pagination -->
    <div style="margin-top: 24px;">
        {{ $rewards->links('partials.pagination') }}
    </div>

    <!-- Modal Form (Tambah / Edit / View) -->
    <div class="modal-overlay" id="rewardModal">
        <div class="modal-content">
            <div class="modal-header">
                <div>
                    <h3 class="modal-title" id="rewardModalTitle">Tambah Hadiah</h3>
                    <p class="modal-subtitle" id="rewardModalSubtitle">Lengkapi informasi hadiah baru</p>
                </div>
                <button class="modal-close">
                    <span class="material-symbols-outlined">close</span>
                </button>
            </div>

            <form id="rewardModalForm" method="POST" enctype="multipart/form-data">
                @csrf
                <input type="hidden" name="_method" id="rewardFormMethod" value="POST">

                <div class="modal-body">
                    <div class="form-group">
                        <label class="form-label">Nama Hadiah <span style="color: red;">*</span></label>
                        <input type="text" name="nama" id="rewardNamaInput" class="form-input" required placeholder="Contoh: Beras Premium 3kg">
                    </div>

                    <div class="form-group">
                        <label class="form-label">Deskripsi <span style="color: red;">*</span></label>
                        <textarea name="deskripsi" id="rewardDeskripsiInput" class="form-input" style="height: 80px;" required placeholder="Contoh: Beras kualitas premium pilihan terbaik."></textarea>
                    </div>

                    <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 16px;">
                        <div class="form-group">
                            <label class="form-label">Biaya Poin <span style="color: red;">*</span></label>
                            <div style="position: relative;">
                                <input type="number" name="biaya_poin" id="rewardBiayaInput" class="form-input" required min="1" placeholder="100">
                                <span style="position: absolute; right: 12px; top: 50%; transform: translateY(-50%); color: #64748b; font-size: 13px;">poin</span>
                            </div>
                        </div>
                        <div class="form-group">
                            <label class="form-label">Stok <span style="color: red;">*</span></label>
                            <input type="number" name="stok" id="rewardStokInput" class="form-input" required min="0" placeholder="50">
                        </div>
                    </div>

                    <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 16px;">
                        <div class="form-group">
                            <label class="form-label">Kategori <span style="color: red;">*</span></label>
                            <select name="kategori" id="rewardKategoriInput" class="form-input">
                                <option value="Sembako">Sembako</option>
                                <option value="Voucher">Voucher</option>
                                <option value="Perabot">Perabot</option>
                            </select>
                        </div>
                        <div class="form-group">
                            <label class="form-label">Mitra</label>
                            <input type="text" name="mitra" id="rewardMitraInput" class="form-input" placeholder="Contoh: Koperasi Tani">
                        </div>
                    </div>

                    <div class="form-group" id="rewardPhotoFormGroup">
                        <label class="form-label">Foto Hadiah</label>
                        <div class="photo-upload-container">
                            <div class="photo-preview-column">
                                <div class="photo-preview-box">
                                    <img id="rewardPhotoPreviewImg" src="" alt="Preview" style="display: none;">
                                    <div id="rewardPhotoPlaceholderText" class="photo-placeholder-text">Belum ada foto</div>
                                </div>
                                <button type="button" class="btn-remove-photo" id="rewardPhotoRemoveBtn" style="display: none;">
                                    <span class="material-symbols-outlined">delete</span>
                                    Hapus Gambar
                                </button>
                            </div>
                            <div class="photo-dropzone" id="rewardPhotoDropzone">
                                <input type="file" name="foto" id="rewardPhotoFileInput" accept="image/*" style="display: none;">
                                <span class="material-symbols-outlined" style="font-size: 32px; color: #94a3b8;">cloud_upload</span>
                                <div style="font-weight: 500; font-size: 13px; margin-top: 8px;">Upload gambar</div>
                                <div style="font-size: 10px; color: #94a3b8; margin-top: 4px;">JPG, PNG (Maks. 3MB)</div>
                            </div>
                            <input type="hidden" name="hapus_foto" id="rewardHapusFotoInput" value="0">
                        </div>
                    </div>
                </div>

                <div class="modal-footer" id="rewardModalFooter">
                    <button type="button" class="btn-modal-cancel">Batal</button>
                    <button type="submit" class="btn-modal-save" id="rewardBtnSubmit">
                        <span class="material-symbols-outlined" style="font-size: 18px; margin-right: 6px;">save</span>
                        Simpan
                    </button>
                </div>
            </form>
        </div>
    </div>

@endsection
