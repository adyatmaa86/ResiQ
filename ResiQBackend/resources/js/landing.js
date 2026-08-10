/**
 * Landing Page Interactive Script
 */
document.addEventListener('DOMContentLoaded', () => {
    // Mobile Menu Elements
    const mobileMenuBtn = document.getElementById('mobile-menu-btn');
    const mobileMenu = document.getElementById('mobile-menu');
    const mobileMenuIcon = document.getElementById('mobile-menu-icon');
    const mobileNavLinks = document.querySelectorAll('.mobile-nav-link');

    // Toggle Mobile Menu
    if (mobileMenuBtn && mobileMenu) {
        mobileMenuBtn.addEventListener('click', () => {
            const isExpanded = mobileMenu.classList.contains('active');

            if (isExpanded) {
                mobileMenu.classList.remove('active');
                if (mobileMenuIcon) mobileMenuIcon.textContent = 'menu';
            } else {
                mobileMenu.classList.add('active');
                if (mobileMenuIcon) mobileMenuIcon.textContent = 'close';
            }
        });

        // Close mobile menu when a nav link is clicked
        mobileNavLinks.forEach(link => {
            link.addEventListener('click', () => {
                mobileMenu.classList.remove('active');
                if (mobileMenuIcon) mobileMenuIcon.textContent = 'menu';
            });
        });
    }

    // Sticky Navbar Scroll Effect
    const navbar = document.querySelector('.landing-navbar');
    if (navbar) {
        window.addEventListener('scroll', () => {
            if (window.scrollY > 20) {
                navbar.classList.add('scrolled');
            } else {
                navbar.classList.remove('scrolled');
            }
        });
    }

    // Handle in-page anchor links: smooth scroll without URL hash changes
    document.querySelectorAll('a[href^="#"]').forEach((link) => {
        link.addEventListener('click', (e) => {
            e.preventDefault();
            const href = link.getAttribute('href');
            const target = href.length > 1 ? document.querySelector(href) : null;
            if (!target) return;

            const headerOffset = (document.querySelector('.landing-navbar')?.offsetHeight ?? 80) + 10;
            const top = target.getBoundingClientRect().top + window.scrollY - headerOffset;
            window.scrollTo({ top: Math.max(top, 0), behavior: 'smooth' });
        });
    });

    // Initialize 3D Circular Ring Carousel (Swiper coverflow override)
    const initSwiperRing = async () => {
        const container = document.querySelector('.mockup-swiper');
        if (!container) return;

        const [{ default: Swiper }, { Autoplay, EffectCoverflow }] = await Promise.all([
            import('swiper'),
            import('swiper/modules'),
        ]);

        const reducedMotion = window.matchMedia('(prefers-reduced-motion: reduce)').matches;

        // Override coverflow transform: true 3D orbital ring
        const renderRing = (sw) => {
            const slideSize = sw.slidesSizesGrid[0] || (window.innerWidth < 640 ? 115 : 170);
            const swiperWidth = sw.el.offsetWidth;
            const center = -sw.translate + swiperWidth / 2;
            const realCount = sw.slides.reduce((max, el) => Math.max(max, Number(el.dataset.swiperSlideIndex) || 0), 0) + 1;
            const step = 360 / realCount;
            const radius = parseFloat(getComputedStyle(sw.el).getPropertyValue('--ring-radius')) || (window.innerWidth < 640 ? 60 : 150);

            sw.slides.forEach((el) => {
                const slideOffset = el.swiperSlideOffset ?? 0;
                const centerOffset = (center - slideOffset - slideSize / 2) / slideSize;
                const angle = -centerOffset * step;
                el.style.transform = `translate3d(${center - slideOffset - slideSize / 2}px, 0, 0) rotateY(${angle}deg) translateZ(${radius}px)`;
                const distance = Math.abs(centerOffset);
                el.style.opacity = distance < 0.5 ? '1' : distance < 1.5 ? '0.75' : '0';
            });
        };

        new Swiper('.mockup-swiper', {
            modules: [Autoplay, EffectCoverflow],
            effect: 'coverflow',
            grabCursor: true,
            centeredSlides: true,
            slidesPerView: 3,
            loop: true,
            speed: 700,
            coverflowEffect: {
                rotate: 0,
                stretch: 0,
                depth: 0,
                scale: 1,
                modifier: 1,
                slideShadows: false,
            },
            breakpoints: {
                0: {
                    slidesPerView: 'auto',
                    centeredSlides: true,
                    spaceBetween: 40,
                },
                640: {
                    slidesPerView: 3,
                    centeredSlides: true,
                    spaceBetween: 0,
                },
            },
            autoplay: reducedMotion ? false : {
                delay: 7000,
                disableOnInteraction: false,
                pauseOnMouseEnter: true,
            },
            on: {
                setTranslate: renderRing,
                slideClick(sw, targetEl) {
                    const slideEl = targetEl && targetEl.closest ? targetEl.closest('.swiper-slide') : null;
                    const real = Number(slideEl?.dataset.swiperSlideIndex);
                    if (Number.isFinite(real)) {
                        sw.slideToLoop(real);
                    }
                },
            },
        });
    };

    // Initialize Guide / Panduan Swiper on mobile
    const initPanduanSwiper = async () => {
        const container = document.querySelector('.panduan-swiper');
        if (!container) return;

        const [{ default: Swiper }, { Pagination }] = await Promise.all([
            import('swiper'),
            import('swiper/modules'),
        ]);

        const panduanSwiper = new Swiper('.panduan-swiper', {
            modules: [Pagination],
            slidesPerView: 1.05,
            spaceBetween: 16,
            centeredSlides: true,
            grabCursor: true,
            pagination: {
                el: '.panduan-pagination',
                clickable: true,
            },
        });

        // Wire up prev/next buttons
        const prevBtn = document.getElementById('panduan-prev');
        const nextBtn = document.getElementById('panduan-next');

        if (prevBtn) prevBtn.addEventListener('click', () => panduanSwiper.slidePrev());
        if (nextBtn) nextBtn.addEventListener('click', () => panduanSwiper.slideNext());

        // Dim prev on first slide, dim next on last slide
        const updateBtnState = () => {
            if (prevBtn) prevBtn.style.opacity = panduanSwiper.isBeginning ? '0.35' : '1';
            if (nextBtn) nextBtn.style.opacity = panduanSwiper.isEnd ? '0.35' : '1';
        };
        panduanSwiper.on('slideChange', updateBtnState);
        updateBtnState();
    };

    initSwiperRing();
    initPanduanSwiper();
});
