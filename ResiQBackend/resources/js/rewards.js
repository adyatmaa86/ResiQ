import Swal from 'sweetalert2';

(() => {
    const modal = document.getElementById('rewardModal');
    if (!modal) return;

    const modalForm = document.getElementById('rewardModalForm');
    const formMethod = document.getElementById('rewardFormMethod');
    const modalTitle = document.getElementById('rewardModalTitle');
    const modalSubtitle = document.getElementById('rewardModalSubtitle');
    const modalFooter = document.getElementById('rewardModalFooter');
    const namaInput = document.getElementById('rewardNamaInput');
    const deskripsiInput = document.getElementById('rewardDeskripsiInput');
    const biayaInput = document.getElementById('rewardBiayaInput');
    const stokInput = document.getElementById('rewardStokInput');
    const kategoriInput = document.getElementById('rewardKategoriInput');
    const mitraInput = document.getElementById('rewardMitraInput');
    const photoPreviewImg = document.getElementById('rewardPhotoPreviewImg');
    const photoPlaceholderText = document.getElementById('rewardPhotoPlaceholderText');
    const photoFileInput = document.getElementById('rewardPhotoFileInput');
    const photoFormGroup = document.getElementById('rewardPhotoFormGroup');
    const photoRemoveBtn = document.getElementById('rewardPhotoRemoveBtn');
    const hapusFotoInput = document.getElementById('rewardHapusFotoInput');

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

    function toggleReadOnly(isReadOnly) {
        namaInput.readOnly = isReadOnly;
        deskripsiInput.readOnly = isReadOnly;
        biayaInput.readOnly = isReadOnly;
        stokInput.readOnly = isReadOnly;
        kategoriInput.disabled = isReadOnly;
        mitraInput.readOnly = isReadOnly;
        if (photoFileInput) photoFileInput.disabled = isReadOnly;
    }

    function fillData(data) {
        namaInput.value = data.nama ?? '';
        deskripsiInput.value = data.deskripsi ?? '';
        biayaInput.value = data.biaya_poin ?? '';
        stokInput.value = data.stok ?? '';
        kategoriInput.value = data.kategori ?? 'Sembako';
        mitraInput.value = data.mitra ?? '';

        if (data.foto_url) {
            photoPreviewImg.src = data.foto_url;
            photoPreviewImg.style.display = 'block';
            photoPlaceholderText.style.display = 'none';
            if (photoRemoveBtn) photoRemoveBtn.style.display = 'inline-flex';
        }
    }

    function fetchReward(id) {
        return fetch('/program-loyalitas/' + id + '/json').then((res) => {
            if (!res.ok) throw new Error('Gagal memuat data');
            return res.json();
        });
    }

    function openCreateModal() {
        resetForm();
        modalTitle.innerText = 'Tambah Hadiah';
        modalSubtitle.innerText = 'Lengkapi informasi hadiah baru';
        modalForm.action = '/program-loyalitas';
        formMethod.value = 'POST';
        toggleReadOnly(false);
        modalFooter.style.display = 'flex';
        if (photoFormGroup) photoFormGroup.style.display = 'block';
        showModal();
    }

    function openEditModal(id) {
        resetForm();
        modalTitle.innerText = 'Edit Hadiah';
        modalSubtitle.innerText = 'Ubah detail informasi hadiah';
        modalForm.action = '/program-loyalitas/' + id;
        formMethod.value = 'POST';

        fetchReward(id)
            .then((data) => {
                fillData(data);
                toggleReadOnly(false);
                modalFooter.style.display = 'flex';
                if (photoFormGroup) photoFormGroup.style.display = 'block';
                showModal();
            })
            .catch(() => {
                Swal.fire({
                    title: 'Gagal',
                    text: 'Gagal memuat data hadiah. Silakan muat ulang halaman.',
                    icon: 'error',
                    confirmButtonColor: '#2e7d32',
                });
            });
    }

    function openViewModal(id) {
        resetForm();
        modalTitle.innerText = 'Detail Hadiah';
        modalSubtitle.innerText = 'Lihat detail informasi hadiah';

        fetchReward(id)
            .then((data) => {
                fillData(data);
                toggleReadOnly(true);
                modalFooter.style.display = 'none';
                showModal();
            })
            .catch(() => {
                Swal.fire({
                    title: 'Gagal',
                    text: 'Gagal memuat data hadiah. Silakan muat ulang halaman.',
                    icon: 'error',
                    confirmButtonColor: '#2e7d32',
                });
            });
    }

    function closeModal() {
        modal.classList.remove('show', 'active');
    }

    function confirmDelete(id, name) {
        Swal.fire({
            title: 'Apakah Anda yakin?',
            text: "Hadiah '" + name + "' akan dihapus secara permanen!",
            icon: 'warning',
            showCancelButton: true,
            confirmButtonColor: '#d33',
            cancelButtonColor: '#3085d6',
            confirmButtonText: 'Ya, Hapus!',
            cancelButtonText: 'Batal',
        }).then((result) => {
            if (result.isConfirmed) {
                document.getElementById('delete-reward-' + id).submit();
            }
        });
    }

    document.addEventListener('click', (e) => {
        if (e.target.closest('.btn-add-reward')) {
            e.preventDefault();
            openCreateModal();
            return;
        }

        const viewBtn = e.target.closest('.action-icon-btn.btn-view-reward');
        if (viewBtn) {
            openViewModal(viewBtn.dataset.id);
            return;
        }

        const editBtn = e.target.closest('.action-icon-btn.btn-edit-reward');
        if (editBtn) {
            openEditModal(editBtn.dataset.id);
            return;
        }

        const deleteBtn = e.target.closest('.action-icon-btn.btn-delete-reward');
        if (deleteBtn) {
            confirmDelete(deleteBtn.dataset.id, deleteBtn.dataset.nama);
            return;
        }

        if (e.target.closest('.modal-close') || e.target.closest('.btn-modal-cancel')) {
            closeModal();
        }
    });

    document.getElementById('rewardPhotoDropzone')?.addEventListener('click', () => {
        photoFileInput.click();
    });

    modal.addEventListener('click', (e) => {
        if (e.target === modal) closeModal();
    });

    if (photoFileInput) {
        photoFileInput.addEventListener('change', () => {
            if (photoFileInput.files && photoFileInput.files[0]) {
                if (hapusFotoInput) hapusFotoInput.value = '0';
                if (photoRemoveBtn) photoRemoveBtn.style.display = 'none';
                const reader = new FileReader();
                reader.onload = (e) => {
                    photoPreviewImg.src = e.target.result;
                    photoPreviewImg.style.display = 'block';
                    photoPlaceholderText.style.display = 'none';
                };
                reader.readAsDataURL(photoFileInput.files[0]);
            }
        });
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
