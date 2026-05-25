<?php

namespace App\Http\Controllers\Auth;

use App\Http\Controllers\Controller;
use App\Http\Requests\Auth\LoginRequest;
use App\Models\User;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Facades\Hash;

class LoginController extends Controller
{
    // Tampilkan halaman login untuk web
    public function showLogin(Request $request)
    {
        if (Auth::check()) {
            // Jika request AJAX dari JS guard, kembalikan JSON
            if ($request->ajax() || $request->wantsJson()) {
                return response()->json([
                    'authenticated' => true,
                    'redirect' => route('dashboard'),
                ]);
            }
            return redirect()->intended(route('dashboard'));
        }

        // Jika request AJAX dari JS guard dan user belum login
        if ($request->ajax() || $request->wantsJson()) {
            return response()->json(['authenticated' => false]);
        }

        // Simpan intended URL ke session berdasarkan query param
        $redirectTarget = match($request->query('redirect')) {
            'lansia' => route('lansia.dashboard'),
            default  => null,
        };

        if ($redirectTarget) {
            $request->session()->put('url.intended', $redirectTarget);
        } else {
            // Hapus intended lama agar tidak redirect ke lansia saat masuk balita
            $request->session()->forget('url.intended');
        }

        // Kirim intended ke view agar bisa disimpan di hidden field form
        $intended = $request->session()->get('url.intended', route('dashboard'));

        // Cegah browser cache halaman login agar tombol back tidak
        // menampilkan halaman login saat user sudah login
        return response()
            ->view('auth.login', compact('intended'))
            ->header('Cache-Control', 'no-store, no-cache, must-revalidate, max-age=0')
            ->header('Pragma', 'no-cache')
            ->header('Expires', '0');
    }

    // Proses login, validasi email dan password, buat session jika berhasil
    public function login(LoginRequest $request)
    {
        $email    = $request->email;
        $password = $request->password;
        $remember = $request->boolean('remember'); // fitur "Ingat Saya"

        // Cari user berdasarkan email
        $user = User::where('email', $email)->first();

        // Cek user ada dan password cocok
        if (!$user || !Hash::check($password, $user->password)) {
            return response()->json([
                'success' => false,
                'message' => 'Email atau kata sandi salah',
            ], 401);
        }

        // Cek role, website hanya untuk kader dan admin
        if (!in_array($user->role, ['admin', 'kader'])) {
            return response()->json([
                'success' => false,
                'message' => 'Akses ditolak. Website ini hanya untuk Kader/Admin. Silakan gunakan aplikasi mobile PosCare.',
            ], 403);
        }

        // Login berhasil - buat session
        Auth::login($user, $remember);

        // Ambil intended URL SEBELUM regenerate (agar tidak hilang)
        // Prioritas: 1) dari request body JSON, 2) dari session, 3) default dashboard
        $redirectTo = $request->input('redirect_to')
            ?: ($request->json('redirect_to'))
            ?: $request->session()->get('url.intended')
            ?: route('dashboard');

        // Regenerate session untuk keamanan (anti session fixation)
        $request->session()->regenerate();

        return response()->json([
            'success'  => true,
            'message'  => 'Login berhasil',
            'redirect' => $redirectTo,
            'data'     => [
                'id'        => $user->id,
                'username'  => $user->username,
                'email'     => $user->email,
                'full_name' => $user->nama_lengkap,
                'role'      => $user->role,
            ],
        ]);
    }

    // Proses logout, hapus session dan redirect ke halaman login
    public function logout(Request $request)
    {
        // Deteksi dari mana user logout (balita atau lansia)
        // berdasarkan Referer header
        $referer    = $request->headers->get('referer', '');
        $isLansia   = str_contains($referer, '/lansia');
        $logoutFrom = $isLansia ? 'lansia' : 'balita';

        Auth::logout();

        $request->session()->invalidate();
        $request->session()->regenerateToken();

        // Redirect ke halaman login yang sesuai dengan asal logout
        if ($isLansia) {
            return redirect()->route('login', ['redirect' => 'lansia'])
                ->with('just_logged_out', true);
        }

        return redirect()->route('login')->with('just_logged_out', true);
    }
}
