@extends('layouts.auth')

@section('title', 'Login - ResiQ Admin')

@section('content')
    <div class="login-card">
        <img src="{{ asset('images/resiq-logo.png') }}" alt="ResiQ Logo" class="login-brand-logo">
        <h1 class="login-title">Papan Kendali Admin</h1>
        <p class="login-subtitle">Silakan masuk ke akun admin Anda</p>

        @if ($errors->any())
            <div class="login-alert" role="alert">
                <span class="material-symbols-outlined">error</span>
                <span>{{ $errors->first() }}</span>
            </div>
        @endif

        <form id="loginForm" action="{{ route('login.submit') }}" method="POST">
            @csrf

            <div class="form-group">
                <label for="surel" class="form-label">Email</label>
                <input type="email" id="surel" name="surel" class="form-input @error('surel') form-input-error @enderror" placeholder="Masukkan email" value="{{ old('surel') }}" required autocomplete="username" autofocus>
            </div>

            <div class="form-group">
                <label for="kata_sandi" class="form-label">Kata Sandi</label>
                <input type="password" id="kata_sandi" name="kata_sandi" class="form-input @error('kata_sandi') form-input-error @enderror" placeholder="Masukkan kata sandi" required autocomplete="current-password">
            </div>

            <div class="form-options">
                <label class="checkbox-container">
                    <input type="checkbox" name="remember" id="remember">
                    <span>Ingat Saya</span>
                </label>
            </div>

            <button type="submit" class="btn-login">Masuk</button>
        </form>
    </div>
@endsection
