<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="UTF-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <meta name="csrf-token" content="{{ csrf_token() }}">
    {{-- Cegah browser cache halaman dalam aplikasi --}}
    <meta http-equiv="Cache-Control" content="no-store, no-cache, must-revalidate, max-age=0">
    <meta http-equiv="Pragma" content="no-cache">
    <meta http-equiv="Expires" content="0">

    <link rel="icon" type="image/png" href="{{ asset('images/poscare-logo.png') }}">
    <title>@yield('title', 'PosCare') - PosCare</title>

    <link rel="stylesheet" href="{{ asset('css/style.css') }}" />
    <link rel="stylesheet" href="{{ asset('css/fontawesome/all.min.css') }}" />
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600&family=Poppins:wght@400;500;600&display=swap" rel="stylesheet">

    @yield('styles')

    <script>
        // ── HISTORY GUARD: Balita Dashboard ──────────────────────────────
        (function() {
            var BALITA_DASHBOARD = '{{ route("dashboard") }}';
            var LANSIA_DASHBOARD = '{{ route("lansia.dashboard") }}';
            var LANDING = '{{ route("landing") }}';

            var navEntry = performance.getEntriesByType('navigation')[0];
            var isBackForward = navEntry && navEntry.type === 'back_forward';

            // Jika halaman ini muncul via back/forward setelah logout → ke landing
            if (isBackForward && sessionStorage.getItem('poscare_just_logged_out') === '1') {
                window.location.replace(LANDING);
                return;
            }

            // Jika zona aktif adalah lansia dan user back ke sini → redirect ke lansia
            var zona = sessionStorage.getItem('poscare_zona');
            if (isBackForward && zona === 'lansia') {
                window.location.replace(LANSIA_DASHBOARD);
                return;
            }

            // Tandai zona aktif = balita
            sessionStorage.setItem('poscare_zona', 'balita');
            sessionStorage.setItem('poscare_logged_in', 'balita');
            // Hapus flag logout karena user sudah masuk dashboard
            sessionStorage.removeItem('poscare_just_logged_out');

            // Push 10 entry buffer
            for (var i = 0; i < 10; i++) {
                history.pushState({ app: 'balita', i: i }, '', window.location.href);
            }

            window.addEventListener('popstate', function(e) {
                if (_balitaNavigating) {
                    _balitaNavigating = false;
                    return;
                }
                // Jika URL berubah ke lansia → redirect paksa kembali ke balita
                if (window.location.pathname.startsWith('/lansia')) {
                    window.location.replace(BALITA_DASHBOARD);
                    return;
                }
                // Isi ulang buffer
                for (var i = 0; i < 10; i++) {
                    history.pushState({ app: 'balita', i: i }, '', window.location.href);
                }
            });
        })();

        var _balitaNavigating = false;
        document.addEventListener('click', function(e) {
            var a = e.target.closest('a');
            if (a && a.href && !a.href.startsWith('javascript')) {
                if (!a.href.includes('/lansia')) {
                    _balitaNavigating = true;
                }
                if (a.href.includes('/lansia')) {
                    sessionStorage.setItem('poscare_zona', 'lansia');
                }
            }
        });
    </script>
</head>
<body>

{{-- NAVBAR - sama persis dengan project lama --}}
<nav class="navbar">
    <div class="navbar-container">
        <span class="navbar-logo">
            <img src="{{ asset('images/poscare-logo.png') }}" alt="PosCare Logo" style="width:32px;height:32px;object-fit:contain;"> PosCare
        </span>
        <ul class="navbar-menu">
            <li><a href="{{ route('dashboard') }}" class="{{ request()->routeIs('dashboard') ? 'active' : '' }}">
                <i class="fas fa-home"></i>Beranda
            </a></li>
            <li><a href="{{ route('anak.index') }}" class="{{ request()->routeIs('anak*') ? 'active' : '' }}">
                <i class="fas fa-users"></i>Data Anak
            </a></li>
            <li><a href="{{ route('jadwal.index') }}" class="{{ request()->routeIs('jadwal*') ? 'active' : '' }}">
                <i class="fas fa-calendar-alt"></i>Jadwal
            </a></li>
            <li><a href="{{ route('edukasi.index') }}" class="{{ request()->routeIs('edukasi*') ? 'active' : '' }}">
                <i class="fas fa-book-open"></i>Edukasi
            </a></li>
            <li><a href="{{ route('imunisasi.index') }}" class="{{ request()->routeIs('imunisasi*') ? 'active' : '' }}">
                <i class="fas fa-syringe"></i>Imunisasi
            </a></li>
            <li><a href="{{ route('laporan.index') }}" class="{{ request()->routeIs('laporan*') ? 'active' : '' }}">
                <i class="fas fa-chart-line"></i>Laporan
            </a></li>
            <li><a href="{{ route('pengaturan.index') }}" class="{{ request()->routeIs('pengaturan*') ? 'active' : '' }}">
                <i class="fas fa-cog"></i>Pengaturan
            </a></li>
        </ul>
        <div class="navbar-actions">
            <a href="{{ route('lansia.dashboard') }}" style="color:#10B981 !important;text-decoration:none;font-weight:500;font-size:0.95rem;padding:0.5rem 1rem;display:inline-flex;align-items:center;gap:0.5rem;" title="Ke Lansia">
                <i class="fas fa-exchange-alt"></i>Lansia
            </a>
            <form method="POST" action="{{ route('logout') }}" id="logoutForm" style="display:inline;">
                @csrf
                <a href="#" onclick="event.preventDefault();document.getElementById('logoutForm').submit();"
                   style="color:#ef4444 !important;text-decoration:none;font-weight:500;font-size:0.95rem;padding:0.5rem 1rem;display:inline-flex;align-items:center;gap:0.5rem;">
                    <i class="fas fa-sign-out-alt"></i>Keluar
                </a>
            </form>
        </div>
    </div>
</nav>

{{-- KONTEN HALAMAN --}}
<div class="container">
    @yield('content')
</div>

<script>
    const CSRF_TOKEN = document.querySelector('meta[name="csrf-token"]').getAttribute('content');
</script>
<script src="{{ asset('js/input-validator.js') }}"></script>

@yield('scripts')

</body>
</html>
