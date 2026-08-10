<!DOCTYPE html>
<html lang="id">
<head>
    @include('partials.head')
    @stack('styles')
</head>
<body class="dashboard-body">
    @include('partials.header')

    @yield('content')

    @stack('scripts')
</body>
</html>
