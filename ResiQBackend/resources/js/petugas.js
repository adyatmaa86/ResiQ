import Swal from 'sweetalert2';

document.addEventListener('DOMContentLoaded', () => {
    const modalOverlay = document.getElementById('modalOverlay');
    const modalContainer = document.getElementById('modalContainer');
    if (!modalContainer) return; // Exit early if we are not on the petugas page

    const btnTambah = document.querySelector('.btn-tambah-petugas');
    const searchInput = document.querySelector('.search-input');
    const filterWilayah = document.querySelector('.filter-wilayah');
    const filterUrutan = document.querySelector('.filter-urutan');
    const toggleBtns = document.querySelectorAll('.toggle-btn');
    const tableBody = document.querySelector('.petugas-table tbody');
    const paginationContainer = document.getElementById('paginationContainer');

    const ROWS_PER_PAGE = 10;
    let currentPage = 1;
    let currentStatus = 'semua';
    let currentWilayah = '';
    let currentSort = 'nama_asc';
    let currentSearch = '';

    const allRows = tableBody ? Array.from(tableBody.querySelectorAll('tr[data-nama]')) : [];

    function openModal() {
        modalOverlay.classList.add('active');
        modalContainer.classList.add('active');
    }

    function closeModal() {
        modalOverlay.classList.remove('active');
        modalContainer.classList.remove('active');
        resetModalForm();
    }

    function clearErrors() {
        modalContainer.querySelectorAll('.field-error').forEach(el => el.remove());
        modalContainer.querySelectorAll('.input-error').forEach(el => el.classList.remove('input-error'));
    }

    function showErrors(errors) {
        clearErrors();
        for (const [field, messages] of Object.entries(errors)) {
            const input = modalContainer.querySelector(`[name="${field}"]`);
            if (!input) continue;
            input.classList.add('input-error');
            const errorEl = document.createElement('span');
            errorEl.className = 'field-error';
            errorEl.textContent = messages[0];
            input.closest('.form-group').appendChild(errorEl);
        }
    }

    function resetModalForm() {
        const form = modalContainer.querySelector('form');
        form.reset();
        form.removeAttribute('data-mode');
        form.removeAttribute('data-id');
        const kataSandiInput = form.querySelector('input[name="kata_sandi"]');
        if (kataSandiInput) kataSandiInput.required = true;
        modalContainer.querySelector('.modal-title').textContent = 'Tambah Petugas';
        form.querySelector('.btn-submit').textContent = 'Simpan';
        form.querySelector('.btn-submit').classList.remove('btn-delete');
        form.querySelector('.btn-submit').style.display = '';
        form.querySelectorAll('input').forEach(input => {
            input.readOnly = false;
            input.disabled = false;
        });
        form.querySelectorAll('select').forEach(sel => {
            sel.disabled = false;
        });
        form.querySelectorAll('.form-group').forEach(g => g.style.display = '');
        const methodInput = form.querySelector('input[name="_method"]');
        if (methodInput) methodInput.remove();
        clearErrors();
    }

    function openTambahModal() {
        resetModalForm();
        modalContainer.querySelector('.modal-title').textContent = 'Tambah Petugas';
        modalContainer.querySelector('form').setAttribute('action', '/petugas');
        openModal();
    }

    function openEditModal(id, nama, surel, nomorHp, alamat, jenisTinggal) {
        resetModalForm();
        modalContainer.querySelector('.modal-title').textContent = 'Edit Petugas';
        const form = modalContainer.querySelector('form');
        form.setAttribute('action', `/petugas/${id}`);
        form.setAttribute('data-mode', 'edit');
        form.setAttribute('data-id', id);
        form.querySelector('input[name="nama"]').value = nama;
        form.querySelector('input[name="surel"]').value = surel;
        form.querySelector('input[name="nomor_hp"]').value = nomorHp;
        form.querySelector('input[name="alamat"]').value = alamat;
        form.querySelector('select[name="jenis_tempat_tinggal"]').value = jenisTinggal || 'Rumah Tapak';

        form.querySelector('input[name="kata_sandi"]').closest('.form-group').style.display = 'none';
        form.querySelector('input[name="kata_sandi"]').required = false;

        let methodInput = form.querySelector('input[name="_method"]');
        if (!methodInput) {
            methodInput = document.createElement('input');
            methodInput.type = 'hidden';
            methodInput.name = '_method';
            form.appendChild(methodInput);
        }
        methodInput.value = 'PUT';

        openModal();
    }

    function openViewModal(nama, surel, nomorHp, alamat, jenisTinggal) {
        resetModalForm();
        modalContainer.querySelector('.modal-title').textContent = 'Detail Petugas';
        const form = modalContainer.querySelector('form');
        form.setAttribute('data-mode', 'view');
        form.querySelector('input[name="nama"]').value = nama;
        form.querySelector('input[name="surel"]').value = surel;
        form.querySelector('input[name="nomor_hp"]').value = nomorHp;
        form.querySelector('input[name="alamat"]').value = alamat;
        form.querySelector('select[name="jenis_tempat_tinggal"]').value = jenisTinggal || '';

        form.querySelector('input[name="kata_sandi"]').closest('.form-group').style.display = 'none';
        form.querySelector('input[name="kata_sandi"]').required = false;

        form.querySelectorAll('input, select').forEach(input => {
            input.readOnly = true;
            input.disabled = true;
        });
        form.querySelector('.btn-submit').style.display = 'none';
        openModal();
    }

    function filterAndSortData() {
        let filteredRows = allRows.filter(row => {
            const nama = row.getAttribute('data-nama')?.toLowerCase() || '';
            const alamat = row.getAttribute('data-alamat')?.toLowerCase() || '';
            const status = row.getAttribute('data-status')?.toLowerCase() || '';

            const matchStatus = currentStatus === 'semua' || status === currentStatus;
            const matchWilayah = !currentWilayah || alamat.includes(currentWilayah);
            const matchSearch = !currentSearch || nama.includes(currentSearch) || alamat.includes(currentSearch);

            return matchStatus && matchWilayah && matchSearch;
        });

        filteredRows.sort((a, b) => {
            if (currentSort === 'nama_asc') {
                return (a.getAttribute('data-nama') || '').localeCompare(b.getAttribute('data-nama') || '');
            }
            return 0;
        });

        const totalPages = Math.ceil(filteredRows.length / ROWS_PER_PAGE);
        if (currentPage > totalPages) currentPage = 1;

        const start = (currentPage - 1) * ROWS_PER_PAGE;
        const pageRows = filteredRows.slice(start, start + ROWS_PER_PAGE);

        tableBody.innerHTML = '';
        if (pageRows.length === 0) {
            const emptyRow = document.createElement('tr');
            emptyRow.innerHTML = '<td colspan="7" style="text-align: center; padding: 2rem; color: #888;">Belum ada data petugas.</td>';
            tableBody.appendChild(emptyRow);
        } else {
            pageRows.forEach((row, index) => {
                const cloned = row.cloneNode(true);
                cloned.querySelector('.td-no').textContent = String(start + index + 1).padStart(2, '0');
                tableBody.appendChild(cloned);
            });
        }

        updatePagination(filteredRows.length);
    }

    function updatePagination(totalRows) {
        const totalPages = Math.ceil(totalRows / ROWS_PER_PAGE);
        if (totalPages <= 1) {
            paginationContainer.style.display = 'none';
            return;
        }
        paginationContainer.style.display = 'flex';
        paginationContainer.innerHTML = '';

        const prevBtn = document.createElement('a');
        prevBtn.href = '#';
        prevBtn.className = 'page-btn';
        prevBtn.innerHTML = '<svg width="18" height="18" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M15 19l-7-7 7-7"></path></svg>';
        prevBtn.addEventListener('click', (e) => {
            e.preventDefault();
            if (currentPage > 1) { currentPage--; filterAndSortData(); }
        });
        paginationContainer.appendChild(prevBtn);

        for (let i = 1; i <= totalPages; i++) {
            const btn = document.createElement('a');
            btn.href = '#';
            btn.className = 'page-btn' + (i === currentPage ? ' active' : '');
            btn.textContent = i;
            btn.addEventListener('click', (e) => {
                e.preventDefault();
                currentPage = i;
                filterAndSortData();
            });
            paginationContainer.appendChild(btn);
        }

        const nextBtn = document.createElement('a');
        nextBtn.href = '#';
        nextBtn.className = 'page-btn';
        nextBtn.innerHTML = '<svg width="18" height="18" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 5l7 7-7 7"></path></svg>';
        nextBtn.addEventListener('click', (e) => {
            e.preventDefault();
            if (currentPage < totalPages) { currentPage++; filterAndSortData(); }
        });
        paginationContainer.appendChild(nextBtn);
    }

    if (btnTambah) {
        btnTambah.addEventListener('click', openTambahModal);
    }

    const modalClose = modalContainer ? modalContainer.querySelector('.modal-close') : null;
    const btnCancel = modalContainer ? modalContainer.querySelector('.btn-cancel') : null;

    if (modalClose) {
        modalClose.addEventListener('click', closeModal);
    }

    if (btnCancel) {
        btnCancel.addEventListener('click', closeModal);
    }

    document.addEventListener('click', (e) => {
        if (e.target === modalOverlay) {
            closeModal();
        }
        if (e.target.closest('.btn-edit')) {
            const row = e.target.closest('tr');
            openEditModal(
                row.getAttribute('data-id'),
                row.getAttribute('data-nama'),
                row.getAttribute('data-surel'),
                row.getAttribute('data-nomor_hp'),
                row.getAttribute('data-alamat'),
                row.getAttribute('data-jenis_tempat_tinggal')
            );
        }
        if (e.target.closest('.btn-view')) {
            const row = e.target.closest('tr');
            openViewModal(
                row.getAttribute('data-nama'),
                row.getAttribute('data-surel'),
                row.getAttribute('data-nomor_hp'),
                row.getAttribute('data-alamat'),
                row.getAttribute('data-jenis_tempat_tinggal')
            );
        }
        if (e.target.closest('.btn-delete')) {
            const row = e.target.closest('tr');
            const id = row.getAttribute('data-id');
            const nama = row.getAttribute('data-nama');

            Swal.fire({
                title: 'Hapus Petugas?',
                text: `Data "${nama}" akan dihapus permanen.`,
                icon: 'warning',
                showCancelButton: true,
                confirmButtonColor: '#ef4444',
                cancelButtonColor: '#64748b',
                confirmButtonText: 'Ya, Hapus',
                cancelButtonText: 'Batal',
            }).then((result) => {
                if (result.isConfirmed) {
                    const deleteForm = document.getElementById('deleteForm');
                    deleteForm.setAttribute('action', `/petugas/${id}`);
                    deleteForm.submit();
                }
            });
        }
    });

    const modalForm = document.getElementById('modalForm');

    if (modalForm) {
        modalForm.addEventListener('submit', async (e) => {
            e.preventDefault();

            clearErrors();

            const formData = new FormData(modalForm);
            const url = modalForm.getAttribute('action');
            const mode = modalForm.getAttribute('data-mode');

            if (mode === 'edit') {
                formData.append('_method', 'PUT');
            }

            try {
                const response = await fetch(url, {
                    method: 'POST',
                    credentials: 'same-origin',
                    headers: {
                        'X-Requested-With': 'XMLHttpRequest',
                        'Accept': 'application/json',
                        'X-CSRF-TOKEN': document.querySelector('meta[name="csrf-token"]')?.content || '',
                    },
                    body: formData,
                });

                if (response.status === 422) {
                    const data = await response.json();
                    showErrors(data.errors || {});
                    return;
                }

                if (response.redirected) {
                    window.location.href = response.url;
                    return;
                }

                window.location.reload();
            } catch (err) {
                modalForm.removeAttribute('onsubmit');
                modalForm.submit();
            }
        });
    }

    if (searchInput) {
        searchInput.addEventListener('input', (e) => {
            currentSearch = e.target.value.toLowerCase();
            currentPage = 1;
            filterAndSortData();
        });
    }

    if (filterWilayah) {
        filterWilayah.addEventListener('change', (e) => {
            currentWilayah = e.target.value;
            currentPage = 1;
            filterAndSortData();
        });
    }

    if (filterUrutan) {
        filterUrutan.addEventListener('change', (e) => {
            currentSort = e.target.value;
            currentPage = 1;
            filterAndSortData();
        });
    }

    toggleBtns.forEach(btn => {
        btn.addEventListener('click', () => {
            toggleBtns.forEach(b => b.classList.remove('active'));
            btn.classList.add('active');
            currentStatus = btn.textContent.toLowerCase();
            currentPage = 1;
            filterAndSortData();
        });
    });
});
