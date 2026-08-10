document.addEventListener('DOMContentLoaded', () => {
    const profileButton = document.getElementById('userProfile');
    const dropdown = document.getElementById('userDropdown');

    if (profileButton && dropdown) {
        profileButton.addEventListener('click', (event) => {
            event.stopPropagation();
            const isOpen = dropdown.classList.toggle('show');
            profileButton.setAttribute('aria-expanded', String(isOpen));
        });

        document.addEventListener('click', (event) => {
            if (!profileButton.contains(event.target) && !dropdown.contains(event.target)) {
                dropdown.classList.remove('show');
                profileButton.setAttribute('aria-expanded', 'false');
            }
        });
    }
});
