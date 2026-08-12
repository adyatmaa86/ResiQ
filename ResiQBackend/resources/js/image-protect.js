document.addEventListener('DOMContentLoaded', () => {
    document.querySelectorAll('img').forEach((img) => {
        img.draggable = false;
    });

    document.addEventListener('contextmenu', (event) => {
        if (event.target.closest('img')) {
            event.preventDefault();
        }
    });
});
