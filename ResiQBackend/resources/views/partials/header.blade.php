@php
    $navMenus = [
        ['label' => 'Dashboard', 'route' => 'dashboard', 'icon' => 'dashboard'],
        ['label' => 'Permintaan Masuk', 'route' => 'permintaan.masuk', 'icon' => 'inbox'],
        ['label' => 'Sedang Berlangsung', 'route' => 'sedang.berlangsung', 'icon' => 'local_shipping'],
        ['label' => 'Selesai Hari Ini', 'route' => 'selesai.hari.ini', 'icon' => 'check_circle'],
        ['label' => 'Total Sampah', 'route' => 'total.sampah', 'icon' => 'recycling'],
        ['label' => 'Petugas', 'route' => 'petugas.index', 'icon' => 'badge'],
        ['label' => 'Tambah Barang', 'route' => 'waste-categories.index', 'icon' => 'library_add'],
        ['label' => 'Riwayat Penjemputan', 'route' => 'riwayat-penjemputan.index', 'icon' => 'history'],
        ['label' => 'Program Loyalitas', 'route' => 'rewards.index', 'icon' => 'card_giftcard'],
    ];
    $currentRoute = request()->route() ? request()->route()->getName() : '';
@endphp

<header class="dashboard-header">
    <button class="header-menu-toggle" id="menuToggle" aria-label="Buka menu" aria-expanded="false">
        <span class="material-symbols-outlined">menu</span>
    </button>

    <div class="header-left">
        <h1 class="header-title">Papan Kendali Admin</h1>
        <div class="header-date">{{ now()->translatedFormat('d F Y') }}</div>
    </div>

    <div class="header-logo">
        <img src="{{ asset('images/resiq-logo.png') }}" alt="ResiQ Logo">
    </div>

    <div class="header-user-section">
        <button class="icon-btn" title="Notifikasi">
            <img src="{{ asset('images/lonceng.png') }}" alt="Notifikasi">
        </button>

        <button class="icon-btn" title="Pengaturan">
            <img src="{{ asset('images/pengaturan.png') }}" alt="Pengaturan">
        </button>

        <div class="user-divider"></div>

        <div class="user-dropdown-wrapper">
            <button type="button" class="user-profile" id="userProfile" aria-haspopup="true" aria-expanded="false">
                <div class="user-avatar" style="background-image: url('{{ auth()->user()->avatar_url }}'); background-size: cover;"></div>
                <div class="user-info">
                    <div class="user-name">{{ auth()->user()->nama }}</div>
                    <div class="user-role">{{ ucfirst(auth()->user()->peran) }}</div>
                </div>
                <span class="material-symbols-outlined dropdown-chevron">expand_more</span>
            </button>

            <div class="user-dropdown" id="userDropdown" role="menu" aria-labelledby="userProfile">
                <div class="dropdown-user-info">
                    <div class="dropdown-user-name">{{ auth()->user()->nama }}</div>
                    <div class="dropdown-user-email">{{ auth()->user()->surel }}</div>
                </div>

                <div class="dropdown-divider"></div>

                <form method="POST" action="{{ route('logout') }}">
                    @csrf
                    <button type="submit" class="dropdown-item dropdown-logout" role="menuitem">
                        <svg width="18" height="18" fill="none" stroke="currentColor" viewBox="0 0 24 24" xmlns="http://www.w3.org/2000/svg">
                            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M17 16l4-4m0 0l-4-4m4 4H7m6 4v1a3 3 0 01-3 3H6a3 3 0 01-3-3V7a3 3 0 013-3h4a3 3 0 013 3v1"></path>
                        </svg>
                        Keluar
                    </button>
                </form>
            </div>
        </div>
    </div>
</header>

<div class="sidebar-overlay" id="sidebarOverlay"></div>
<aside class="sidebar-drawer" id="sidebarDrawer" aria-label="Menu navigasi">
    <div class="sidebar-brand">
        <img src="{{ asset('images/resiq-logo.png') }}" alt="ResiQ">
        <span>Papan Kendali</span>
        <button class="sidebar-close" id="sidebarClose" aria-label="Tutup menu">
            <span class="material-symbols-outlined">close</span>
        </button>
    </div>
    <nav class="sidebar-nav">
        @foreach ($navMenus as $menu)
            @php
                $isActive = $currentRoute === $menu['route'] || str_starts_with($currentRoute, $menu['route'] . '.');
            @endphp
            <a href="{{ route($menu['route']) }}" class="sidebar-link {{ $isActive ? 'active' : '' }}">
                <span class="material-symbols-outlined">{{ $menu['icon'] }}</span>
                <span>{{ $menu['label'] }}</span>
            </a>
        @endforeach
    </nav>
    <div class="sidebar-footer">
        <div class="sidebar-icons">
            <button class="sidebar-icon-btn" title="Notifikasi">
                <img src="{{ asset('images/lonceng.png') }}" alt="Notifikasi">
            </button>
            <button class="sidebar-icon-btn" title="Pengaturan">
                <img src="{{ asset('images/pengaturan.png') }}" alt="Pengaturan">
            </button>
        </div>
        <div class="sidebar-profile">
            <div class="user-avatar" style="background-image: url('{{ auth()->user()->avatar_url }}'); background-size: cover;"></div>
            <div class="sidebar-profile-info">
                <div class="sidebar-profile-name">{{ auth()->user()->nama }}</div>
                <div class="sidebar-profile-role">{{ ucfirst(auth()->user()->peran) }}</div>
            </div>
        </div>
        <form method="POST" action="{{ route('logout') }}">
            @csrf
            <button type="submit" class="sidebar-logout-btn">
                <svg width="16" height="16" fill="none" stroke="currentColor" viewBox="0 0 24 24" xmlns="http://www.w3.org/2000/svg">
                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M17 16l4-4m0 0l-4-4m4 4H7m6 4v1a3 3 0 01-3 3H6a3 3 0 01-3-3V7a3 3 0 013-3h4a3 3 0 013 3v1"></path>
                </svg>
                Keluar
            </button>
        </form>
    </div>
</aside>
