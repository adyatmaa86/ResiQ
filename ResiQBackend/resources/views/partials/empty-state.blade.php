<div class="empty-state {{ ($small ?? false) ? 'empty-state-small' : '' }}">
    <img src="{{ asset('images/resiq-logo.png') }}" alt="ResiQ" class="empty-state-logo">
    <p class="empty-state-text">{{ $message }}</p>
</div>
