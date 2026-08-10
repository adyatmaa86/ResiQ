import Swal from 'sweetalert2';

document.querySelector('select[name="status"]')?.addEventListener('change', (e) => {
    e.target.form.submit();
});

document.addEventListener('click', (e) => {
    const deleteBtn = e.target.closest('.btn-icon-action.btn-delete[data-action]');
    if (!deleteBtn) return;

    const id = deleteBtn.dataset.id;
    const nama = deleteBtn.dataset.nama;
    const action = deleteBtn.dataset.action;

    Swal.fire({
        title: 'Hapus Riwayat?',
        text: 'Riwayat "' + nama + '" (PR' + String(id).padStart(3, '0') + ') akan dihapus permanen.\nData dan poin terkait ikut terhapus dan tidak dapat dikembalikan.',
        icon: 'warning',
        showCancelButton: true,
        confirmButtonColor: '#ef4444',
        cancelButtonColor: '#64748b',
        confirmButtonText: 'Ya, Hapus',
        cancelButtonText: 'Batal',
    }).then((result) => {
        if (result.isConfirmed) {
            const form = document.getElementById('deleteRiwayatForm');
            form.setAttribute('action', action);
            form.submit();
        }
    });
});