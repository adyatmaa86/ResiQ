@extends('layouts.app')

@section('title', 'Tambah Jenis Sampah - ResiQ Admin')

@section('content')
    <!-- Page Title -->
    <a href="{{ route('dashboard') }}" class="btn-back">
        <span class="material-symbols-outlined">arrow_back</span>
        Kembali
    </a>

    <div class="page-header-row">
        <div>
            <h2 class="page-title">Tambah Jenis Sampah</h2>
            <p class="page-subtitle">Kelola Jenis Sampah yang tersedia</p>
        </div>
        <div>
            <button class="btn-add-barang">
                <span class="material-symbols-outlined">add</span>
                Tambah Jenis Sampah
            </button>
        </div>
    </div>

    <!-- Search bar -->
    <div class="filter-card" style="margin-bottom: 24px;">
        <form method="GET" action="{{ route('waste-categories.index') }}" style="display: flex; width: 100%; gap: 12px; align-items: center;">
            <div style="position: relative; flex: 1;">
                <input type="text" name="q" value="{{ $search }}" class="filter-select" placeholder="Cari Jenis Sampah..." style="width: 100%; padding-left: 36px;">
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
                    <th>NAMA JENIS SAMPAH</th>
                    <th>DESKRIPSI</th>
                    <th>POIN/KG</th>
                    <th>PANDUAN PENANGANAN</th>
                    <th style="text-align: center;">AKSI</th>
                </tr>
            </thead>
            <tbody>
                @forelse ($categories as $index => $cat)
                    <tr>
                        <td>
                            <div class="waste-name-cell">
                                @if($cat->foto)
                                    <img src="{{ Storage::disk('public')->url($cat->foto) }}" class="waste-thumb-img" alt="{{ $cat->nama_kelas }}">
                                @else
                                    <div class="waste-avatar-placeholder">
                                        {{ mb_substr($cat->nama_kelas, 0, 2) }}
                                    </div>
                                @endif
                                <strong>{{ $cat->nama_kelas }}</strong>
                            </div>
                        </td>
                        <td>{{ $cat->deskripsi }}</td>
                        <td style="color: #2e7d32; font-weight: 700;">{{ $cat->poin_per_kilogram }} Poin</td>
                        <td>{{ \Illuminate\Support\Str::limit($cat->panduan_penanganan, 50) }}</td>
                        <td style="text-align: center;">
                            <div class="action-buttons-cell">
                                <button data-id="{{ $cat->id }}" class="action-icon-btn btn-view" title="Lihat Detail">
                                    <svg width="18" height="18" fill="none" stroke="currentColor" viewBox="0 0 24 24" xmlns="http://www.w3.org/2000/svg">
                                        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M15 12a3 3 0 11-6 0 3 3 0 016 0z"></path>
                                        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M2.458 12C3.732 7.943 7.523 5 12 5c4.478 0 8.268 2.943 9.542 7-1.274 4.057-5.064 7-9.542 7-4.477 0-8.268-2.943-9.542-7z"></path>
                                    </svg>
                                </button>
                                <button data-id="{{ $cat->id }}" class="action-icon-btn btn-edit" title="Edit">
                                    <svg width="18" height="18" fill="none" stroke="currentColor" viewBox="0 0 24 24" xmlns="http://www.w3.org/2000/svg">
                                        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M11 5H6a2 2 0 00-2 2v11a2 2 0 002 2h11a2 2 0 002-2v-5m-1.414-9.414a2 2 0 112.828 2.828L11.828 15H9v-2.828l8.586-8.586z"></path>
                                    </svg>
                                </button>
                                <form id="delete-form-{{ $cat->id }}" method="POST" action="{{ route('waste-categories.destroy', $cat->id) }}" style="display:inline;">
                                    @csrf
                                    @method('DELETE')
                                    <button type="button" data-id="{{ $cat->id }}" data-nama="{{ $cat->nama_kelas }}" class="action-icon-btn btn-delete" title="Hapus">
                                        <svg width="18" height="18" fill="none" stroke="currentColor" viewBox="0 0 24 24" xmlns="http://www.w3.org/2000/svg">
                                            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M19 7l-.867 12.142A2 2 0 0116.138 21H7.862a2 2 0 01-1.995-1.858L5 7m5 4v6m4-6v6m1-10V4a1 1 0 00-1-1h-4a1 1 0 00-1 1v3M4 7h16"></path>
                                        </svg>
                                    </button>
                                </form>
                            </div>
                        </td>
                    </tr>
                @empty
                    <tr>
                        <td colspan="5" style="text-align: center; color: #888; padding: 40px;">
                            @include('partials.empty-state', ['message' => 'Belum ada jenis sampah terdaftar.'])
                        </td>
                    </tr>
                @endforelse
            </tbody>
        </table>
    </main>

    <!-- Pagination -->
    <div style="margin-top: 24px;">
        {{ $categories->links('partials.pagination') }}
    </div>

    <!-- Modal Form (Tambah / Edit / View) -->
    <div class="modal-overlay" id="wasteModal">
        <div class="modal-content">
            <div class="modal-header">
                <div>
                    <h3 class="modal-title" id="modalTitle">Tambah Jenis Sampah</h3>
                    <p class="modal-subtitle" id="modalSubtitle">Lengkapi informasi jenis sampah baru</p>
                </div>
                <button class="modal-close">
                    <span class="material-symbols-outlined">close</span>
                </button>
            </div>
            
            <form id="modalForm" method="POST" enctype="multipart/form-data">
                @csrf
                <input type="hidden" name="_method" id="formMethod" value="POST">
                
                <div class="modal-body">
                    <div class="form-group">
                        <label class="form-label">Nama Sampah <span style="color: red;">*</span></label>
                        <input type="text" name="nama_kelas" id="namaKelasInput" class="form-input" required placeholder="Contoh: Kaleng Aluminium">
                    </div>

                    <div class="form-group">
                        <label class="form-label">Deskripsi <span style="color: red;">*</span></label>
                        <textarea name="deskripsi" id="deskripsiInput" class="form-input" style="height: 80px;" required placeholder="Contoh: Kaleng minuman aluminium bekas yang dapat didaur ulang."></textarea>
                    </div>

                    <div class="form-group">
                        <label class="form-label">Poin per Kg <span style="color: red;">*</span></label>
                        <div style="position: relative;">
                            <input type="number" name="poin_per_kilogram" id="poinInput" class="form-input" required min="0" placeholder="250">
                            <span style="position: absolute; right: 12px; top: 50%; transform: translateY(-50%); color: #64748b; font-size: 13px;">poin</span>
                        </div>
                    </div>

                    <div class="form-group">
                        <label class="form-label">Panduan Penanganan <span style="color: red;">*</span></label>
                        <textarea name="panduan_penanganan" id="panduanInput" class="form-input" style="height: 100px;" required placeholder="Contoh: Kosongkan sisa cairan di dalam kaleng..."></textarea>
                    </div>

                    <div class="form-group" id="photoFormGroup">
                        <label class="form-label">Contoh Gambar <span style="color: red;">*</span></label>
                        <div class="photo-upload-container">
                            <div class="photo-preview-column">
                                <div class="photo-preview-box">
                                    <img id="photoPreviewImg" src="" alt="Preview" style="display: none;">
                                    <div id="photoPlaceholderText" class="photo-placeholder-text">Belum ada foto</div>
                                </div>
                                <button type="button" class="btn-remove-photo" id="photoRemoveBtn" style="display: none;">
                                    <span class="material-symbols-outlined">delete</span>
                                    Hapus Gambar
                                </button>
                            </div>
                            <div class="photo-dropzone" id="photoDropzone">
                                <input type="file" name="foto" id="photoFileInput" accept="image/*" style="display: none;">
                                <span class="material-symbols-outlined" style="font-size: 32px; color: #94a3b8;">cloud_upload</span>
                                <div style="font-weight: 500; font-size: 13px; margin-top: 8px;">Upload gambar</div>
                                <div style="font-size: 10px; color: #94a3b8; margin-top: 4px;">JPG, PNG (Maks. 3MB)</div>
                            </div>
                            <input type="hidden" name="hapus_foto" id="hapusFotoInput" value="0">
                        </div>
                    </div>
                </div>

                <div class="modal-footer" id="modalFooter">
                    <button type="button" class="btn-modal-cancel">Batal</button>
                    <button type="submit" class="btn-modal-save" id="btnSubmit">
                        <span class="material-symbols-outlined" style="font-size: 18px; margin-right: 6px;">save</span>
                        Simpan
                    </button>
                </div>
            </form>
        </div>
    </div>

@endsection
