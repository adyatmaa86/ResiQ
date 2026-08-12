import Swal from 'sweetalert2';

(() => {
    const modal = document.getElementById('wasteModal');
    if (!modal) return;

const modalForm = document.getElementById('modalForm');
const formMethod = document.getElementById('formMethod');
const modalTitle = document.getElementById('modalTitle');
const modalSubtitle = document.getElementById('modalSubtitle');
const modalFooter = document.getElementById('modalFooter');
const namaKelasInput = document.getElementById('namaKelasInput');
const deskripsiInput = document.getElementById('deskripsiInput');
const poinInput = document.getElementById('poinInput');
const panduanInput = document.getElementById('panduanInput');
const photoPreviewImg = document.getElementById('photoPreviewImg');
const photoPlaceholderText = document.getElementById('photoPlaceholderText');
const photoFileInput = document.getElementById('photoFileInput');
const photoFormGroup = document.getElementById('photoFormGroup');
const photoRemoveBtn = document.getElementById('photoRemoveBtn');
const hapusFotoInput = document.getElementById('hapusFotoInput');

function showModal() {
    modal.classList.add('show', 'active');
}

function resetForm() {
    modalForm.reset();
    photoPreviewImg.src = '';
    photoPreviewImg.style.display = 'none';
    photoPlaceholderText.style.display = 'block';
    if (photoRemoveBtn) photoRemoveBtn.style.display = 'none';
    if (hapusFotoInput) hapusFotoInput.value = '0';
}

function toggleInputsReadOnly(isReadOnly) {
    namaKelasInput.readOnly = isReadOnly;
    deskripsiInput.readOnly = isReadOnly;
    poinInput.readOnly = isReadOnly;
    panduanInput.readOnly = isReadOnly;
    if (photoFileInput) photoFileInput.disabled = isReadOnly;
}

function fillCategoryData(data) {
    namaKelasInput.value = data.nama_kelas;
    deskripsiInput.value = data.deskripsi;
    poinInput.value = data.poin_per_kilogram;
    panduanInput.value = data.panduan_penanganan;

    if (data.foto_url) {
        photoPreviewImg.src = data.foto_url;
        photoPreviewImg.style.display = 'block';
        photoPlaceholderText.style.display = 'none';
        if (photoRemoveBtn) photoRemoveBtn.style.display = 'inline-flex';
    }
}

function fetchCategory(id) {
    return fetch('/tambah-barang/' + id + '/json').then((res) => {
        if (!res.ok) throw new Error('Gagal memuat data');
        return res.json();
    });
}

function openCreateModal() {
    resetForm();
    modalTitle.innerText = 'Tambah Jenis Sampah';
    modalSubtitle.innerText = 'Lengkapi informasi jenis sampah baru';
    modalForm.action = '/tambah-barang';
    formMethod.value = 'POST';

    toggleInputsReadOnly(false);
    modalFooter.style.display = 'flex';
    if (photoFormGroup) photoFormGroup.style.display = 'block';

    showModal();
}

function openEditModal(id) {
    resetForm();
    modalTitle.innerText = 'Edit Jenis Sampah';
    modalSubtitle.innerText = 'Ubah detail informasi jenis sampah';
    modalForm.action = '/tambah-barang/' + id;
    formMethod.value = 'POST';

    fetchCategory(id)
        .then((data) => {
            fillCategoryData(data);
            toggleInputsReadOnly(false);
            modalFooter.style.display = 'flex';
            if (photoFormGroup) photoFormGroup.style.display = 'block';
            showModal();
        })
        .catch(() => {
            Swal.fire({
                title: 'Gagal',
                text: 'Gagal memuat data jenis sampah. Silakan muat ulang halaman.',
                icon: 'error',
                confirmButtonColor: '#2e7d32',
            });
        });
}

function openViewModal(id) {
    resetForm();
    modalTitle.innerText = 'Detail Jenis Sampah';
    modalSubtitle.innerText = 'Lihat detail informasi jenis sampah';

    fetchCategory(id)
        .then((data) => {
            fillCategoryData(data);
            toggleInputsReadOnly(true);
            modalFooter.style.display = 'none';
            showModal();
        })
        .catch(() => {
            Swal.fire({
                title: 'Gagal',
                text: 'Gagal memuat data jenis sampah. Silakan muat ulang halaman.',
                icon: 'error',
                confirmButtonColor: '#2e7d32',
            });
        });
}

function closeModal() {
    modal.classList.remove('show', 'active');
}

function previewImage() {
    if (photoFileInput && photoFileInput.files && photoFileInput.files[0]) {
        if (hapusFotoInput) hapusFotoInput.value = '0';
        if (photoRemoveBtn) photoRemoveBtn.style.display = 'none';
        const reader = new FileReader();
        reader.onload = function (e) {
            photoPreviewImg.src = e.target.result;
            photoPreviewImg.style.display = 'block';
            photoPlaceholderText.style.display = 'none';
        };
        reader.readAsDataURL(photoFileInput.files[0]);
    }
}

function confirmDelete(id, name) {
    Swal.fire({
        title: 'Apakah Anda yakin?',
        text: "Jenis sampah '" + name + "' akan dihapus secara permanen!",
        icon: 'warning',
        showCancelButton: true,
        confirmButtonColor: '#d33',
        cancelButtonColor: '#3085d6',
        confirmButtonText: 'Ya, Hapus!',
        cancelButtonText: 'Batal',
    }).then((result) => {
        if (result.isConfirmed) {
            document.getElementById('delete-form-' + id).submit();
        }
    });
}

document.addEventListener('click', (e) => {
    const addBtn = e.target.closest('.btn-add-barang');
    if (addBtn) {
        e.preventDefault();
        openCreateModal();
        return;
    }

    const viewBtn = e.target.closest('.action-icon-btn.btn-view');
    if (viewBtn) {
        openViewModal(viewBtn.dataset.id);
        return;
    }

    const editBtn = e.target.closest('.action-icon-btn.btn-edit');
    if (editBtn) {
        openEditModal(editBtn.dataset.id);
        return;
    }

    const deleteBtn = e.target.closest('.action-icon-btn.btn-delete');
    if (deleteBtn) {
        confirmDelete(deleteBtn.dataset.id, deleteBtn.dataset.nama);
        return;
    }

    if (e.target.closest('.modal-close')) {
        closeModal();
        return;
    }

    if (e.target.closest('.btn-modal-cancel')) {
        closeModal();
    }
});

document.getElementById('photoDropzone')?.addEventListener('click', () => {
    photoFileInput.click();
});

modal.addEventListener('click', (e) => {
    if (e.target === modal) closeModal();
});

if (photoFileInput) {
    photoFileInput.addEventListener('change', previewImage);
}

if (photoRemoveBtn) {
    photoRemoveBtn.addEventListener('click', () => {
        if (hapusFotoInput) hapusFotoInput.value = '1';
        photoPreviewImg.src = '';
        photoPreviewImg.style.display = 'none';
        photoPlaceholderText.style.display = 'block';
        photoFileInput.value = '';
        photoRemoveBtn.style.display = 'none';
    });
}
})();