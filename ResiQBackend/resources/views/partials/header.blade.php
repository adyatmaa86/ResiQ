<header class="dashboard-header">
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
