<!DOCTYPE html>
<html lang="id" class="scroll-smooth overflow-x-hidden">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <meta name="csrf-token" content="{{ csrf_token() }}">
    <title>ResiQ - Recycle Smart Intelligence Quotient</title>
    <meta name="description" content="RESIQ mengubah cara Anda mengelola sampah dengan teknologi AI cerdas. Dapatkan poin reward dari setiap sampah yang Anda pilah!">
    
    <!-- Open Graph / Facebook / WhatsApp Meta Tags -->
    <meta property="og:type" content="website">
    <meta property="og:title" content="ResiQ - Recycle Smart Intelligence Quotient">
    <meta property="og:description" content="Ubah sampahmu jadi poin reward menarik dengan teknologi AI pemilah sampah otomatis.">
    <meta property="og:image" content="{{ asset('images/resiq-logo.png') }}">
    
    <!-- Twitter Meta Tags -->
    <meta name="twitter:card" content="summary_large_image">
    <meta name="twitter:title" content="ResiQ - Recycle Smart Intelligence Quotient">
    <meta name="twitter:description" content="Ubah sampahmu jadi poin reward menarik dengan teknologi AI pemilah sampah otomatis.">

    <!-- Swiper CSS -->
    <link rel="icon" type="image/png" href="{{ asset('images/logoTab.png') }}">
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;600;700;800&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=Material+Symbols+Outlined:opsz,wght,FILL,GRAD@24,400,0,0" />
    @vite(['resources/css/app.css', 'resources/js/app.js'])
</head>
<body class="bg-slate-50 font-sans text-slate-800 antialiased overflow-x-hidden w-full">

    <!-- Header / Navbar -->
    <header class="landing-navbar fixed inset-x-0 top-0 z-50 bg-white/95 backdrop-blur-md w-full max-w-full">
        <div class="max-w-7xl mx-auto w-full px-4 sm:px-6 md:px-12 h-16 sm:h-20 flex items-center justify-between relative">
            <a href="{{ route('landing') }}" class="flex items-center">
                <img src="{{ asset('images/resiq-logo.png') }}" alt="ResiQ Logo" class="h-8 sm:h-12 md:h-16 w-auto object-contain">
            </a>
            
            <nav class="hidden md:flex items-center gap-8 lg:gap-10 absolute left-1/2 -translate-x-1/2">
                <a href="#fitur" class="text-sm font-medium text-slate-600 hover:text-green-600 transition-colors">Fitur</a>
                <a href="#panduan" class="text-sm font-medium text-slate-600 hover:text-green-600 transition-colors">Panduan</a>
                <a href="#download" class="text-sm font-medium text-slate-600 hover:text-green-600 transition-colors">Download</a>
                <a href="#tentang" class="text-sm font-medium text-slate-600 hover:text-green-600 transition-colors">Tentang</a>
            </nav>

            <!-- Mobile Hamburger Menu Button -->
            <button id="mobile-menu-btn" class="md:hidden text-slate-700 hover:text-green-600 focus:outline-none p-2 rounded-lg hover:bg-slate-100 transition-colors" aria-label="Toggle navigation">
                <span id="mobile-menu-icon" class="material-symbols-outlined text-2xl">menu</span>
            </button>
        </div>

        <!-- Mobile Drawer Navigation -->
        <div id="mobile-menu" class="md:hidden bg-white/95 backdrop-blur-md border-b border-slate-100 px-6">
            <div class="flex flex-col gap-2 py-4">
                <a href="#fitur" class="mobile-nav-link text-slate-700 hover:text-green-600 font-semibold text-sm py-2.5 px-3 rounded-lg hover:bg-green-50/50 transition-all">Fitur</a>
                <a href="#panduan" class="mobile-nav-link text-slate-700 hover:text-green-600 font-semibold text-sm py-2.5 px-3 rounded-lg hover:bg-green-50/50 transition-all">Panduan</a>
                <a href="#download" class="mobile-nav-link text-slate-700 hover:text-green-600 font-semibold text-sm py-2.5 px-3 rounded-lg hover:bg-green-50/50 transition-all">Download</a>
                <a href="#tentang" class="mobile-nav-link text-slate-700 hover:text-green-600 font-semibold text-sm py-2.5 px-3 rounded-lg hover:bg-green-50/50 transition-all">Tentang</a>
            </div>
        </div>
    </header>

    <!-- Hero Section -->
    <section id="hero" class="hero-section min-h-screen flex items-center relative overflow-hidden w-full max-w-full pt-32 sm:pt-36 md:pt-40 pb-20 sm:pb-24" style="background-image: url('{{ asset('images/hero-background.jpeg') }}'); background-size: cover; background-position: center;">
        <!-- Blurred background blobs to mimic mockups -->
        <div class="absolute top-1/4 right-0 w-64 sm:w-96 h-64 sm:h-96 bg-green-200/30 rounded-full blur-3xl -z-10 pointer-events-none"></div>
        <div class="absolute bottom-10 left-10 w-56 sm:w-80 h-56 sm:h-80 bg-green-100/20 rounded-full blur-3xl -z-10 pointer-events-none"></div>
        <div class="hero-overlay"></div>

        <div class="max-w-7xl mx-auto w-full px-4 sm:px-6 md:px-12 grid md:grid-cols-12 gap-8 md:gap-12 items-center relative z-10">
            
            <!-- Left Info column (5 cols for content text) -->
            <div class="md:col-span-5 space-y-4 sm:space-y-6 text-center md:text-left w-full max-w-full">
                <h1 class="text-2xl sm:text-4xl md:text-5xl lg:text-[48px] font-extrabold text-[#0f172a] leading-tight sm:leading-[1.12] tracking-tight">
                    Recycle Smart<br class="hidden sm:inline">
                    Intelligence Quotient
                </h1>
                
                <h2 class="text-base sm:text-lg md:text-xl font-bold text-[#16a34a] tracking-wide">Sampahmu Punya Nilai</h2>
                
                <p class="text-slate-600 text-xs sm:text-sm md:text-[15px] leading-relaxed sm:leading-[1.65] max-w-xl mx-auto md:mx-0">
                    RESIQ mengubah cara Anda mengelola sampah. Dengan teknologi AI yang cerdas, setiap sampah yang Anda pisahkan memberikan poin reward. Tukarkan poin Anda dengan hadiah menarik dan bantu lindungi lingkungan!
                </p>

                <div class="flex flex-col sm:flex-row gap-3 sm:gap-4 pt-2 sm:pt-4">
                    <a href="{{ asset('apk/ResiQ-App.apk') }}" download class="btn-primary-green px-6 py-3.5 rounded-xl font-bold flex items-center justify-center gap-2 text-sm shadow-md shadow-green-500/20 hover:shadow-green-500/30 transition-all w-full sm:w-auto">
                        <span class="material-symbols-outlined text-[18px]">smartphone</span>
                        Download Sekarang
                    </a>
                    <a href="#panduan" class="bg-white border border-green-500 text-green-600 hover:bg-green-50/30 px-6 py-3.5 rounded-xl font-bold flex items-center justify-center gap-2 text-sm transition-all w-full sm:w-auto">
                        <span class="material-symbols-outlined text-[18px] text-green-600">menu_book</span>
                        Lihat Panduan
                    </a>
                </div>
            </div>

            <!-- Right Device Mockup with 3D Circular Ring Carousel -->
            <div class="md:col-span-7 flex justify-center md:justify-end relative overflow-hidden py-4 w-full max-w-full">
                <div class="w-full max-w-[280px] sm:max-w-[440px] lg:max-w-[520px] overflow-hidden">
                    @php
                        $mockupScreens = [
                            '11.png',
                            '22.jpeg',
                            '33.jpeg',
                            '44.jpeg',
                            '55.jpeg',
                        ];
                    @endphp
                    <div class="swiper mockup-swiper">
                        <div class="swiper-wrapper">
                            @foreach ($mockupScreens as $index => $screen)
                                <div class="swiper-slide">
                                    <div class="mockup-phone">
                                        <div class="camera"></div>
                                        <div class="display">
                                            <img src="{{ asset('images/landing/' . $screen) }}" alt="ResiQ Mobile App Screen {{ $index + 1 }}">
                                        </div>
                                    </div>
                                </div>
                            @endforeach
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </section>

    <!-- Metrics Strip (Strictly Responsive Grid) -->
    <section class="bg-white py-12 sm:py-16 md:py-20 border-y border-slate-100 w-full overflow-hidden">
        <div class="max-w-7xl mx-auto px-4 sm:px-6 grid grid-cols-2 sm:grid-cols-4 gap-6 sm:gap-0 sm:divide-x divide-slate-100 text-center w-full">
            <div class="px-2 sm:px-4">
                <div class="text-2xl sm:text-3xl md:text-4xl font-extrabold text-green-600">500K+</div>
                <div class="text-[10px] sm:text-xs font-semibold text-slate-500 mt-1.5 uppercase tracking-wider">Pengguna Aktif</div>
            </div>
            <div class="px-2 sm:px-4">
                <div class="text-2xl sm:text-3xl md:text-4xl font-extrabold text-green-600">2.5M Kg</div>
                <div class="text-[10px] sm:text-xs font-semibold text-slate-500 mt-1.5 uppercase tracking-wider">Sampah Dikumpulkan</div>
            </div>
            <div class="px-2 sm:px-4">
                <div class="text-2xl sm:text-3xl md:text-4xl font-extrabold text-green-600">45K+</div>
                <div class="text-[10px] sm:text-xs font-semibold text-slate-500 mt-1.5 uppercase tracking-wider">Hadiah Ditukar</div>
            </div>
            <div class="px-2 sm:px-4">
                <div class="text-2xl sm:text-3xl md:text-4xl font-extrabold text-green-600">98%</div>
                <div class="text-[10px] sm:text-xs font-semibold text-slate-500 mt-1.5 uppercase tracking-wider">Rating Pengguna</div>
            </div>
        </div>
    </section>

    <!-- Features Section -->
    <section id="fitur" class="py-20 sm:py-28 md:py-32 bg-slate-50 w-full overflow-hidden">
        <div class="max-w-7xl mx-auto px-4 sm:px-6">
            <div class="text-center max-w-2xl mx-auto mb-12 sm:mb-16 md:mb-20 space-y-3 sm:space-y-4">
                <h2 class="text-2xl sm:text-3xl md:text-4xl font-extrabold text-slate-900">Fitur Unggulan RESIQ</h2>
                <p class="text-slate-600 text-xs sm:text-sm font-medium">Inovasi teknologi untuk pengelolaan sampah yang lebih cerdas dan menguntungkan.</p>
            </div>

            <div class="grid grid-cols-2 md:grid-cols-3 gap-4 sm:gap-6 md:gap-8">
                <!-- Feature 1 -->
                <div class="feature-card p-5 sm:p-8 rounded-2xl sm:rounded-3xl flex flex-col items-center text-center">
                    <div class="feature-icon-wrapper w-11 h-11 sm:w-16 sm:h-16 rounded-xl sm:rounded-2xl flex items-center justify-center mb-4 sm:mb-6">
                        <img src="{{ asset('images/landing/deteksi-ai-cerdas.png') }}" alt="Deteksi AI" class="w-6 h-6 sm:w-8 sm:h-8 object-contain">
                    </div>
                    <h3 class="text-xs sm:text-lg font-bold text-slate-900 mb-1.5 sm:mb-2">Deteksi AI Cerdas</h3>
                    <p class="text-slate-500 text-[11px] sm:text-sm leading-relaxed">
                        Teknologi AI mengidentifikasi jenis sampah dengan akurasi 95%, menyediakan poin yang Anda dapat sesuai klasifikasi.
                    </p>
                </div>

                <!-- Feature 2 -->
                <div class="feature-card p-5 sm:p-8 rounded-2xl sm:rounded-3xl flex flex-col items-center text-center">
                    <div class="feature-icon-wrapper w-11 h-11 sm:w-16 sm:h-16 rounded-xl sm:rounded-2xl flex items-center justify-center mb-4 sm:mb-6">
                        <img src="{{ asset('images/landing/aplikasi-mobile.png') }}" alt="Aplikasi Mobile" class="w-6 h-6 sm:w-8 sm:h-8 object-contain">
                    </div>
                    <h3 class="text-xs sm:text-lg font-bold text-slate-900 mb-1.5 sm:mb-2">Aplikasi Mobile</h3>
                    <p class="text-slate-500 text-[11px] sm:text-sm leading-relaxed">
                        Aplikasi PWA modern yang ringan, cepat, dan bisa digunakan offline. Kompatibel dengan semua perangkat.
                    </p>
                </div>

                <!-- Feature 3 -->
                <div class="feature-card p-5 sm:p-8 rounded-2xl sm:rounded-3xl flex flex-col items-center text-center">
                    <div class="feature-icon-wrapper w-11 h-11 sm:w-16 sm:h-16 rounded-xl sm:rounded-2xl flex items-center justify-center mb-4 sm:mb-6">
                        <img src="{{ asset('images/landing/tukar-poin.png') }}" alt="Tukar Poin" class="w-6 h-6 sm:w-8 sm:h-8 object-contain">
                    </div>
                    <h3 class="text-xs sm:text-lg font-bold text-slate-900 mb-1.5 sm:mb-2">Tukar Poin</h3>
                    <p class="text-slate-500 text-[11px] sm:text-sm leading-relaxed">
                        Kumpulkan poin dari setiap penjemputan dan tukarkan dengan hadiah menarik, voucher, atau donasi sosial.
                    </p>
                </div>

                <!-- Feature 4 -->
                <div class="feature-card p-5 sm:p-8 rounded-2xl sm:rounded-3xl flex flex-col items-center text-center">
                    <div class="feature-icon-wrapper w-11 h-11 sm:w-16 sm:h-16 rounded-xl sm:rounded-2xl flex items-center justify-center mb-4 sm:mb-6">
                        <img src="{{ asset('images/landing/penjemputan-terjadwal.png') }}" alt="Penjemputan Terjadwal" class="w-6 h-6 sm:w-8 sm:h-8 object-contain">
                    </div>
                    <h3 class="text-xs sm:text-lg font-bold text-slate-900 mb-1.5 sm:mb-2">Penjemputan Terjadwal</h3>
                    <p class="text-slate-500 text-[11px] sm:text-sm leading-relaxed">
                        Jadwalkan penjemputan sampah di rumah Anda. Petugas terlatih akan datang sesuai waktu yang Anda pilih.
                    </p>
                </div>

                <!-- Feature 5 -->
                <div class="feature-card p-5 sm:p-8 rounded-2xl sm:rounded-3xl flex flex-col items-center text-center">
                    <div class="feature-icon-wrapper w-11 h-11 sm:w-16 sm:h-16 rounded-xl sm:rounded-2xl flex items-center justify-center mb-4 sm:mb-6">
                        <img src="{{ asset('images/landing/program-edukasi.png') }}" alt="Program Edukasi" class="w-6 h-6 sm:w-8 sm:h-8 object-contain">
                    </div>
                    <h3 class="text-xs sm:text-lg font-bold text-slate-900 mb-1.5 sm:mb-2">Program Edukasi</h3>
                    <p class="text-slate-500 text-[11px] sm:text-sm leading-relaxed">
                        Pelajari cara pilah sampah yang benar melalui konten edukatif interaktif dan gamifikasi yang menyenangkan.
                    </p>
                </div>

                <!-- Feature 6 -->
                <div class="feature-card p-5 sm:p-8 rounded-2xl sm:rounded-3xl flex flex-col items-center text-center">
                    <div class="feature-icon-wrapper w-11 h-11 sm:w-16 sm:h-16 rounded-xl sm:rounded-2xl flex items-center justify-center mb-4 sm:mb-6">
                        <img src="{{ asset('images/landing/leaderboard-komunitas.png') }}" alt="Leaderboard Komunitas" class="w-6 h-6 sm:w-8 sm:h-8 object-contain">
                    </div>
                    <h3 class="text-xs sm:text-lg font-bold text-slate-900 mb-1.5 sm:mb-2">Leaderboard Komunitas</h3>
                    <p class="text-slate-500 text-[11px] sm:text-sm leading-relaxed">
                        Kompetisi sehat dengan tetangga Anda untuk menjadi pengguna paling aktif dalam program daur ulang.
                    </p>
                </div>
            </div>
        </div>
    </section>

    <!-- Installation & Usage Guide -->
    <section id="panduan" class="py-20 sm:py-28 md:py-32 bg-[#F8FAFC] w-full overflow-hidden">
        <div class="max-w-7xl mx-auto px-4 sm:px-6">
            <div class="text-center max-w-2xl mx-auto mb-12 sm:mb-16 md:mb-20 space-y-3 sm:space-y-4">
                <h2 class="text-2xl sm:text-3xl md:text-4xl font-extrabold text-slate-900">Panduan Instalasi & Penggunaan</h2>
                <p class="text-slate-600 text-xs sm:text-sm font-medium">Langkah mudah untuk mulai menggunakan aplikasi RESIQ di semua perangkat Anda.</p>
            </div>

            @php
                $panduanSteps = [
                    [
                        'step' => 1,
                        'title' => 'Instalasi di iOS',
                        'items' => [
                            'Buka App Store di perangkat iOS Anda',
                            'Cari "RESIQ" di search bar',
                            'Tekan tombol "Get" atau ikon unduh',
                            'Verifikasi dengan Face ID atau Touch ID',
                            'Tunggu instalasi selesai, aplikasi siap digunakan',
                            'Login dengan nomor telepon atau email Anda',
                        ],
                    ],
                    [
                        'step' => 2,
                        'title' => 'Instalasi di Android',
                        'items' => [
                            'Buka Google Play Store di perangkat Android',
                            'Cari "RESIQ" aplikasi daur ulang',
                            'Tekan tombol "Pasang" untuk download',
                            'Terima permission yang dibutuhkan aplikasi',
                            'Tunggu proses instalasi selesai',
                            'Buka aplikasi dan daftar akun baru',
                        ],
                    ],
                    [
                        'step' => 3,
                        'title' => 'Penggunaan Pertama',
                        'items' => [
                            'Selesaikan registrasi dengan data pribadi Anda',
                            'Verifikasi nomor telepon dengan OTP',
                            'Set lokasi alamat untuk penjemputan',
                            'Pilih jenis sampah yang ingin diajukan',
                            'Foto sampah menggunakan kamera aplikasi',
                            'Ajukan permintaan penjemputan',
                        ],
                    ],
                    [
                        'step' => 4,
                        'title' => 'Tips & Trik Maksimalkan Poin',
                        'items' => [
                            'Pilah sampah dengan benar untuk akurasi AI lebih tinggi',
                            'Ambil foto yang jelas dari berbagai sudut',
                            'Ajukan penjemputan secara rutin untuk bonus poin',
                            'Ikuti program edukasi untuk unlock achievement',
                            'Ajak teman untuk bonus referral tambahan',
                            'Check selalu event untuk kompetisi bulanan',
                        ],
                    ],
                ];
            @endphp

            <!-- Desktop View: Grid Layout (Hidden on Mobile) -->
            <div class="hidden md:grid grid-cols-2 gap-8">
                @foreach ($panduanSteps as $card)
                    <div class="step-card p-8">
                        <div class="flex items-center gap-4 mb-6">
                            <span class="step-badge">{{ $card['step'] }}</span>
                            <h3 class="text-lg font-extrabold text-slate-900">{{ $card['title'] }}</h3>
                        </div>
                        <ul class="space-y-4">
                            @foreach ($card['items'] as $item)
                                <li class="flex items-start gap-3">
                                    <span class="material-symbols-outlined text-green-600 text-sm mt-0.5">check</span>
                                    <span class="text-sm text-slate-600">{{ $item }}</span>
                                </li>
                            @endforeach
                        </ul>
                    </div>
                @endforeach
            </div>

            <!-- Mobile View: Swiper Carousel (Hidden on Desktop) -->
            <div class="block md:hidden">
                <div class="swiper panduan-swiper">
                    <div class="swiper-wrapper">
                        @foreach ($panduanSteps as $card)
                            <div class="swiper-slide">
                                <div class="step-card p-6 h-full">
                                    <div class="flex items-center gap-3 mb-5">
                                        <span class="step-badge">{{ $card['step'] }}</span>
                                        <h3 class="text-base font-extrabold text-slate-900">{{ $card['title'] }}</h3>
                                    </div>
                                    <ul class="space-y-3">
                                        @foreach ($card['items'] as $item)
                                            <li class="flex items-start gap-2.5">
                                                <span class="material-symbols-outlined text-green-600 text-sm mt-0.5">check</span>
                                                <span class="text-xs text-slate-600 leading-relaxed">{{ $item }}</span>
                                            </li>
                                        @endforeach
                                    </ul>
                                </div>
                            </div>
                        @endforeach
                    </div>
                </div>

                <!-- Navigation Controls (Arrow Buttons & Pagination) -->
                <div class="flex items-center justify-between mt-2 px-2">
                    <button id="panduan-prev" class="w-9 h-9 rounded-full bg-white shadow-md border border-slate-200 flex items-center justify-center text-slate-700 hover:bg-green-50 hover:border-green-500 hover:text-green-600 active:scale-95 transition-all">
                        <span class="material-symbols-outlined text-lg">chevron_left</span>
                    </button>
                    
                    <div class="swiper-pagination panduan-pagination !static !w-auto"></div>

                    <button id="panduan-next" class="w-9 h-9 rounded-full bg-white shadow-md border border-slate-200 flex items-center justify-center text-slate-700 hover:bg-green-50 hover:border-green-500 hover:text-green-600 active:scale-95 transition-all">
                        <span class="material-symbols-outlined text-lg">chevron_right</span>
                    </button>
                </div>
            </div>
        </div>
    </section>

    <!-- Bottom CTA Banner Section -->
    <section id="download" class="py-20 sm:py-28 md:py-32 bg-green-600 text-white text-center w-full overflow-hidden">
        <div class="max-w-4xl mx-auto px-4 sm:px-6 space-y-6 sm:space-y-8">
            <h2 class="text-2xl sm:text-3xl md:text-4xl font-extrabold">Mulai Daur Ulang Hari Ini</h2>
            <p class="text-green-100 max-w-2xl mx-auto text-sm sm:text-base md:text-lg leading-relaxed">
                Bergabunglah dengan ribuan pengguna yang telah mengubah cara mereka mengelola sampah. Gratis, mudah, dan menguntungkan!
            </p>
            
            <div class="flex flex-col sm:flex-row justify-center items-center gap-4 sm:gap-6 pt-4 sm:pt-6">
                <a href="#" class="w-full sm:w-auto bg-white text-slate-900 px-7 py-3.5 rounded-xl font-bold text-sm flex items-center justify-center gap-3 shadow-md hover:bg-slate-50 transition-all">
                    <img src="{{ asset('images/apple.png') }}" alt="App Store" class="h-6 w-6 object-contain">
                    <div class="text-left leading-tight">
                        <div class="text-[10px] text-slate-500 font-semibold uppercase">Download di</div>
                        <div class="text-sm font-bold">App Store</div>
                    </div>
                </a>
                <a href="#" class="w-full sm:w-auto bg-white text-slate-900 px-7 py-3.5 rounded-xl font-bold text-sm flex items-center justify-center gap-3 shadow-md hover:bg-slate-50 transition-all">
                    <img src="{{ asset('images/playstore.png') }}" alt="Google Play" class="h-6 w-6 object-contain">
                    <div class="text-left leading-tight">
                        <div class="text-[10px] text-slate-500 font-semibold uppercase">Download di</div>
                        <div class="text-sm font-bold">Google Play</div>
                    </div>
                </a>
            </div>
        </div>
    </section>

    <!-- Footer -->
    <footer id="tentang" class="bg-slate-950 py-12 sm:py-16 text-center text-xs text-slate-500 border-t border-slate-900 w-full overflow-hidden">
        <div class="max-w-7xl mx-auto px-4 sm:px-6 space-y-6">
            <p>© 2026 RESIQ. Recycle Smart Intelligence Quotient. Semua hak dilindungi.</p>
            <div class="flex flex-wrap justify-center gap-4 sm:gap-6 text-slate-400">
                <a href="#" class="hover:text-green-500 transition-colors">Kebijakan Privasi</a>
                <a href="#" class="hover:text-green-500 transition-colors">Syarat & Ketentuan</a>
                <a href="#" class="hover:text-green-500 transition-colors">Hubungi Kami</a>
            </div>
        </div>
    </footer>
</body>
</html>
