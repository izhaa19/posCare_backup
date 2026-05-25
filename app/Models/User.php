<?php

namespace App\Models;

use Illuminate\Foundation\Auth\User as Authenticatable;
use Illuminate\Notifications\Notifiable;
use Laravel\Sanctum\HasApiTokens;

class User extends Authenticatable
{
    use HasApiTokens, Notifiable;

    protected $table = 'users';

    public $timestamps = true;

    protected $fillable = [
        'username',
        'password',
        'nama_lengkap',
        'email',
        'no_telp',
        'nik',
        'role',
        'profile_image_url',
        'reset_otp_code',
        'reset_otp_expires_at',
        'fcm_token',
    ];

    protected $hidden = [
        'password',
        'reset_otp_code', // sembunyikan OTP dari response
    ];

    protected $casts = [
        'reset_otp_expires_at' => 'datetime',
    ];

    // Relasi ke tabel anak, satu user (orang tua) punya banyak anak
    public function anak()
    {
        return $this->hasMany(Anak::class);
    }

    // Relasi ke tabel jadwal, user yang membuat jadwal posyandu
    public function jadwal()
    {
        return $this->hasMany(Jadwal::class, 'created_by');
    }

    // Relasi ke tabel laporan, user yang membuat laporan
    public function laporan()
    {
        return $this->hasMany(Laporan::class, 'created_by');
    }

    // Scope untuk filter user dengan role admin
    public function scopeAdmin($query)
    {
        return $query->where('role', 'admin');
    }

    // Scope untuk filter user dengan role orangtua
    public function scopeOrangtua($query)
    {
        return $query->where('role', 'orangtua');
    }

    // Scope untuk filter user dengan role kader
    public function scopeKader($query)
    {
        return $query->where('role', 'kader');
    }

    // Scope untuk filter user dengan role wali lansia
    public function scopeWaliLansia($query)
    {
        return $query->where('role', 'wali_lansia');
    }

    // Cek apakah user adalah admin
    public function isAdmin(): bool
    {
        return $this->role === 'admin';
    }

    // Cek apakah user adalah kader (termasuk admin)
    public function isKader(): bool
    {
        return in_array($this->role, ['admin', 'kader']);
    }

    // Cek apakah user adalah orangtua
    public function isOrangtua(): bool
    {
        return $this->role === 'orangtua';
    }

    // Cek apakah user adalah wali lansia
    public function isWaliLansia(): bool
    {
        return $this->role === 'wali_lansia';
    }

    // Cek apakah user adalah pengguna mobile (orangtua atau wali lansia)
    public function isMobileUser(): bool
    {
        return in_array($this->role, ['orangtua', 'wali_lansia']);
    }
}
