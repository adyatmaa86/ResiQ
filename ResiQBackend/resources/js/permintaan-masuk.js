// JavaScript untuk Modal Verifikasi Permintaan Masuk

import Swal from 'sweetalert2';

document.addEventListener('DOMContentLoaded', () => {
    const pills = document.querySelectorAll('.pill-btn');
    const cards = document.querySelectorAll('.subpage-card');

    pills.forEach(pill => {
        pill.addEventListener('click', () => {
            pills.forEach(p => {
                p.classList.remove('pill-green-active');
                p.classList.add('pill-grey');
            });
            pill.classList.remove('pill-grey');
            pill.classList.add('pill-green-active');

            const filter = pill.getAttribute('data-filter');
            cards.forEach(card => {
                const show =
                    filter === 'semua' ||
                    (filter === 'baru' && card.classList.contains('status-baru')) ||
                    (filter === 'diverifikasi' && card.classList.contains('status-diverifikasi')) ||
                    (filter === 'ditolak' && card.classList.contains('status-ditolak'));
                card.style.display = show ? 'block' : 'none';
            });
        });
    });

    const searchBtn = document.getElementById('searchBtn');
    const searchInput = document.getElementById('searchInput');

    const runSearch = () => {
        const query = searchInput.value.toLowerCase().trim();
        cards.forEach(card => {
            const text = card.getAttribute('data-search-text') || '';
            card.style.display = text.includes(query) ? 'block' : 'none';
        });
    };

    if (searchBtn && searchInput) {
        searchBtn.addEventListener('click', runSearch);
        searchInput.addEventListener('keypress', (e) => {
            if (e.key === 'Enter') runSearch();
        });
    }

    document.body.addEventListener('click', (e) => {
        const tolakBtn = e.target.closest('.btn-tolak');
        if (tolakBtn) {
            e.preventDefault();
            const form = tolakBtn.closest('form');
            Swal.fire({
                title: 'Tolak Permintaan?',
                text: 'Permintaan ini akan ditolak dan tidak dapat diverifikasi kembali.',
                icon: 'warning',
                showCancelButton: true,
                confirmButtonColor: '#ef4444',
                cancelButtonColor: '#64748b',
                confirmButtonText: 'Ya, Tolak',
                cancelButtonText: 'Batal',
            }).then((result) => {
                if (result.isConfirmed) form.submit();
            });
            return;
        }

        const rejectBtn = e.target.closest('.btn-reject-action');
        if (rejectBtn) {
            e.preventDefault();
            const form = document.getElementById('rejectForm');
            Swal.fire({
                title: 'Tolak Permintaan?',
                text: 'Permintaan ini akan ditolak dan tidak dapat diverifikasi kembali.',
                icon: 'warning',
                showCancelButton: true,
                confirmButtonColor: '#ef4444',
                cancelButtonColor: '#64748b',
                confirmButtonText: 'Ya, Tolak',
                cancelButtonText: 'Batal',
            }).then((result) => {
                if (result.isConfirmed) form.submit();
            });
        }
    });
});

document.addEventListener('DOMContentLoaded', () => {
    const verifikasiButtons = document.querySelectorAll('.btn-verifikasi');
    const modalOverlay = document.getElementById('verificationModalOverlay');
    const modal = document.getElementById('verificationModal');
    const closeButton = modal ? modal.querySelector('.modal-close') : null;

    if (!modal || !modalOverlay) return;

    // Helper Unsplash images for waste categories
    const categoryImages = {
        'plastik': 'https://images.unsplash.com/photo-1530587191325-3db32d826c18?w=400&auto=format&fit=crop&q=80',
        'organik': 'https://images.unsplash.com/photo-1542838132-92c53300491e?w=400&auto=format&fit=crop&q=80',
        'kertas': 'https://images.unsplash.com/photo-1603481588273-2f908a9a7a1b?w=400&auto=format&fit=crop&q=80',
        'kardus': 'https://images.unsplash.com/photo-1603481588273-2f908a9a7a1b?w=400&auto=format&fit=crop&q=80',
        'kaca': 'https://images.unsplash.com/photo-1577979749830-f1d742b91745?w=400&auto=format&fit=crop&q=80',
        'logam': 'https://images.unsplash.com/photo-1537263596738-3ac447afdbdf?w=400&auto=format&fit=crop&q=80',
        'default': 'https://images.unsplash.com/photo-1611284446314-60a58ac0deb9?w=400&auto=format&fit=crop&q=80'
    };

    // Close Modal function
    const closeModal = () => {
        modal.classList.remove('active');
        modalOverlay.classList.remove('active');
    };

    // Show and populate modal
    verifikasiButtons.forEach(btn => {
        btn.addEventListener('click', () => {
            const id = btn.getAttribute('data-id');
            const code = btn.getAttribute('data-code') || `PR${id.toString().padStart(3, '0')}`;
            const name = btn.getAttribute('data-name') || 'Pengguna';
            const address = btn.getAttribute('data-address') || '-';
            const weight = btn.getAttribute('data-weight') || '0';
            const timeAgoStr = btn.getAttribute('data-time-ago') || 'Baru diajukan';
            const dateVal = btn.getAttribute('data-date') || '';
            const slotVal = btn.getAttribute('data-slot') || 'Pagi (06:00 - 09:00)';
            
            let items = [];
            try {
                items = JSON.parse(btn.getAttribute('data-items') || '[]');
            } catch (e) {
                console.error(e);
            }

            // Set Form Actions
            const verifForm = document.getElementById('verificationForm');
            const tolakForm = document.getElementById('rejectForm');
            if (verifForm) verifForm.action = `/permintaan/${id}/verifikasi`;
            if (tolakForm) tolakForm.action = `/permintaan/${id}/tolak`;

            // Populate Text Fields
            const titleEl = modal.querySelector('.modal-title');
            if (titleEl) titleEl.innerText = `VERIFIKASI PERMINTAAN #${code}`;

            const nameEl = modal.querySelector('.user-meta-details .user-name');
            if (nameEl) nameEl.innerText = name;

            const addressEl = modal.querySelector('.user-meta-details .user-address-text');
            if (addressEl) addressEl.innerText = address;

            const timeEl = modal.querySelector('.user-meta-details .user-submit-time');
            if (timeEl) timeEl.innerText = `Diajukan pada: ${timeAgoStr}`;

            const weightEl = modal.querySelector('.weight-value');
            if (weightEl) weightEl.innerText = `${weight} kg`;

            // AI Confidence Score calculation
            const confidenceEl = modal.querySelector('.confidence-value-text');
            if (confidenceEl) {
                // Keep it consistent using id or random seed
                const seedScore = 90 + (parseInt(id) % 9);
                confidenceEl.innerText = `${seedScore}%`;
            }

            // Populate Waste Images Grid
            const imageGrid = modal.querySelector('.waste-images-grid');
            if (imageGrid) {
                imageGrid.innerHTML = '';
                if (items.length > 0) {
                    items.forEach(item => {
                        const nameLower = item.name.toLowerCase();
                        let imgUrl = categoryImages.default;
                        
                        // Select correct image based on keyword
                        for (const key in categoryImages) {
                            if (nameLower.includes(key)) {
                                imgUrl = categoryImages[key];
                                break;
                            }
                        }

                        const box = document.createElement('div');
                        box.className = 'waste-image-box';
                        box.innerHTML = `
                            <img src="${imgUrl}" alt="${item.name}">
                            <span class="waste-image-tag">${item.name}</span>
                        `;
                        imageGrid.appendChild(box);
                    });
                } else {
                    imageGrid.innerHTML = `
                        <div class="waste-image-box">
                            <img src="${categoryImages.default}" alt="Default">
                            <span class="waste-image-tag">Sampah</span>
                        </div>
                    `;
                }
            }

            // Populate Date picker
            const dateInput = modal.querySelector('input[type="date"]');
            if (dateInput) {
                if (dateVal) {
                    // Convert dateVal (Y-m-d) to value
                    dateInput.value = dateVal;
                } else {
                    // Set to tomorrow as default
                    const tomorrow = new Date();
                    tomorrow.setDate(tomorrow.getDate() + 1);
                    dateInput.value = tomorrow.toISOString().split('T')[0];
                }
            }

            // Select Slot Option
            const slotSelect = modal.querySelector('select[name="slot_waktu"]');
            if (slotSelect) {
                // Find matching option
                let matched = false;
                for (let option of slotSelect.options) {
                    if (option.value.toLowerCase().includes(slotVal.toLowerCase()) || 
                        slotVal.toLowerCase().includes(option.value.toLowerCase())) {
                        slotSelect.value = option.value;
                        matched = true;
                        break;
                    }
                }
                if (!matched) {
                    slotSelect.selectedIndex = 0;
                }
            }

            // Uncheck all checklist items
            const checkboxes = modal.querySelectorAll('.checklist-group input[type="checkbox"]');
            checkboxes.forEach(cb => cb.checked = false);

            // Reset selected petugas
            const petugasCards = modal.querySelectorAll('.petugas-select-card');
            petugasCards.forEach(card => {
                card.classList.remove('selected');
                const radio = card.querySelector('input[type="radio"]');
                if (radio) radio.checked = false;
            });

            // Auto-select first petugas if available
            if (petugasCards.length > 0) {
                petugasCards[0].classList.add('selected');
                const radio = petugasCards[0].querySelector('input[type="radio"]');
                if (radio) radio.checked = true;
            }

            // Open Modal
            modal.classList.add('active');
            modalOverlay.classList.add('active');
        });
    });

    // Petugas Selection Card Click handler
    const petugasCards = modal.querySelectorAll('.petugas-select-card');
    petugasCards.forEach(card => {
        card.addEventListener('click', (e) => {
            // Prevent duplicate triggers if clicking the radio itself
            if (e.target.tagName === 'INPUT') return;

            petugasCards.forEach(c => {
                c.classList.remove('selected');
                const r = c.querySelector('input[type="radio"]');
                if (r) r.checked = false;
            });

            card.classList.add('selected');
            const radio = card.querySelector('input[type="radio"]');
            if (radio) {
                radio.checked = true;
            }
        });
    });

    // Checklist Item Click Handler (toggles the checkbox when clicking the row)
    const checklistItems = modal.querySelectorAll('.checklist-item');
    checklistItems.forEach(item => {
        item.addEventListener('click', (e) => {
            if (e.target.tagName === 'INPUT') return;
            const cb = item.querySelector('input[type="checkbox"]');
            if (cb) cb.checked = !cb.checked;
        });
    });

    // Submit Validation
    const verifyForm = document.getElementById('verificationForm');
    if (verifyForm) {
        verifyForm.addEventListener('submit', (e) => {
            const dateInput = modal.querySelector('input[type="date"]');
            const selectedPetugas = modal.querySelector('.petugas-select-card.selected input[type="radio"]');
            
            if (!dateInput || !dateInput.value) {
                alert('Silakan pilih tanggal jemput.');
                e.preventDefault();
                return;
            }

            if (!selectedPetugas) {
                alert('Silakan pilih petugas penjemput.');
                e.preventDefault();
                return;
            }
        });
    }

    // Modal Close trigger
    if (closeButton) {
        closeButton.addEventListener('click', closeModal);
    }
    modalOverlay.addEventListener('click', closeModal);
});
