<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\BaseApiController;
use App\Models\MasterVaksin;
use App\Models\Anak;
use Carbon\Carbon;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Hash;

// Controller untuk endpoint mobile yang tidak tercakup controller lain
class MobileController extends BaseApiController
{
    // Ambil data profil user yang sedang login
    public function getProfile(Request $request)
    {
        $user = $request->user();

        return $this->successResponse([
            'id'                => $user->id,
            'username'          => $user->username,
            'email'             => $user->email,
            'no_telp'           => $user->no_telp,
            'nik'               => $user->nik,
            'nama_lengkap'      => $user->nama_lengkap,
            'profile_image_url' => $user->profile_image_url,
            'level'             => $user->role,
            'role'              => $user->role,
        ], 'Detail pengguna berhasil dimuat.');
    }

    // Update profil user termasuk upload foto base64
    public function updateProfile(Request $request)
    {
        $user = $request->user();

        $request->validate([
            'nama_lengkap'         => 'sometimes|string|max:255',
            'username'             => 'sometimes|string|unique:users,username,' . $user->id,
            'email'                => 'sometimes|email|unique:users,email,' . $user->id,
            'no_telp'              => 'sometimes|string|max:20',
            'profile_image_base64' => 'sometimes|string',
        ]);

        $updateData = $request->only(['nama_lengkap', 'username', 'email', 'no_telp']);

        // Handle upload foto base64
        if ($request->filled('profile_image_base64')) {
            $base64 = $request->profile_image_base64;

            if (str_contains($base64, ';base64,')) {
                [, $base64] = explode(';base64,', $base64);
            }

            $imageData = base64_decode($base64);
            if ($imageData === false) {
                return $this->errorResponse('Base64 tidak valid.', 400);
            }

            $fileName  = 'profile_' . $user->id . '_' . time() . '.jpg';
            $uploadDir = public_path('uploads/profile_images/');

            if (!is_dir($uploadDir)) {
                mkdir($uploadDir, 0755, true);
            }

            file_put_contents($uploadDir . $fileName, $imageData);
            $updateData['profile_image_url'] = url('uploads/profile_images/' . $fileName);
        }

        $user->update($updateData);

        return $this->successResponse(null, 'Profil berhasil diperbarui.');
    }

    // Ganti password dari aplikasi mobile
    public function changePassword(Request $request)
    {
        $request->validate([
            'password_lama' => 'required|string',
            'password_baru' => 'required|string|min:6',
        ]);

        $user = $request->user();

        if (!Hash::check($request->password_lama, $user->password)) {
            return $this->errorResponse('Password lama tidak sesuai', 400);
        }

        $user->update(['password' => Hash::make($request->password_baru)]);

        return $this->successResponse(null, 'Password berhasil diubah.');
    }

    // Simpan FCM token untuk push notification
    public function saveFcmToken(Request $request)
    {
        $request->validate([
            'fcm_token' => 'required|string',
        ]);

        $token  = $request->fcm_token;
        $userId = $request->user()->id;

        // Hapus token yang sama dari user lain (1 device = 1 user aktif)
        \App\Models\User::where('fcm_token', $token)
            ->where('id', '!=', $userId)
            ->update(['fcm_token' => null]);

        $request->user()->update(['fcm_token' => $token]);

        return $this->successResponse(null, 'FCM token berhasil disimpan.');
    }

    // Ambil daftar notifikasi dengan filter layanan (semua/balita/lansia)
    public function getNotifikasi(Request $request)
    {
        $layanan = $request->get('layanan', 'semua');

        $query = DB::table('notifikasi')
            ->select('id', 'judul', 'pesan', 'tipe', 'is_read', 'created_at')
            ->orderBy('created_at', 'desc')
            ->limit(50);

        if ($layanan === 'lansia') {
            $query->where('tipe', 'jadwal_lansia');
        } elseif ($layanan === 'balita') {
            $query->where('tipe', '!=', 'jadwal_lansia');
        }
        // 'semua' = tidak filter

        $data = $query->get();

        return $this->successResponse($data, 'Notifikasi berhasil dimuat.');
    }

    // Hitung jumlah notifikasi yang belum dibaca
    public function unreadCount()
    {
        $unread = DB::table('notifikasi')->where('is_read', 0)->count();

        return $this->successResponse(['unread' => $unread], 'Berhasil.');
    }

    // Tandai notifikasi sebagai sudah dibaca (satu atau semua)
    public function markRead(Request $request)
    {
        $id = $request->input('id');

        if ($id) {
            DB::table('notifikasi')->where('id', $id)->update(['is_read' => 1]);
        } else {
            DB::table('notifikasi')->where('is_read', 0)->update(['is_read' => 1]);
        }

        return $this->successResponse(null, 'Notifikasi berhasil ditandai sudah dibaca.');
    }

    // Ambil data standar BB/U WHO berdasarkan gender dan z-score
    public function getBbu(Request $request)
    {
        $request->validate([
            'gender'  => 'required|string|in:L,P',
            'z_score' => 'required|numeric',
        ]);

        $data = DB::table('who_zscore_bbu')
            ->select('usia_bulan', 'berat_badan_kg')
            ->where('jenis_kelamin', $request->gender)
            ->where('z_score', $request->z_score)
            ->orderBy('usia_bulan', 'asc')
            ->get();

        return $this->successResponse($data, 'Data standar BB/U berhasil dimuat.');
    }

    // Ambil jumlah total vaksin yang tersedia
    public function getVaccinesCount()
    {
        $total = MasterVaksin::count();

        return $this->successResponse(
            ['total_vaccines' => $total],
            'Jumlah total vaksin berhasil dimuat.'
        );
    }

    // Ambil vaksin berikutnya yang belum diberikan berdasarkan umur anak
    public function getNextVaccine(Request $request)
    {
        $request->validate([
            'id_balita' => 'required|integer|exists:anak,id',
        ]);

        $anak      = Anak::aktif()->findOrFail($request->id_balita);
        $umurBulan = Carbon::parse($anak->tanggal_lahir)->diffInMonths(now());

        $next = MasterVaksin::where('usia_minimal_bulan', '<=', $umurBulan)
            ->whereNotIn('id', function ($q) use ($request) {
                $q->select('master_vaksin_id')
                  ->from('imunisasi')
                  ->where('anak_id', $request->id_balita);
            })
            ->orderBy('usia_minimal_bulan', 'asc')
            ->first();

        if ($next) {
            return $this->successResponse([
                'nextVaccine' => [
                    'id'                  => $next->id,
                    'nama_vaksin'         => $next->nama_vaksin,
                    'usia_minimal_bulan'  => $next->usia_minimal_bulan,
                    'usia_maksimal_bulan' => $next->usia_maksimal_bulan,
                    'keterangan'          => $next->keterangan,
                ],
            ], 'Vaksin berikutnya ditemukan.');
        }

        return $this->successResponse(
            ['nextVaccine' => null],
            'Semua vaksin wajib sudah diberikan.'
        );
    }

    // Ambil riwayat vaksin yang sudah diberikan ke anak
    public function getVaccineHistory(Request $request)
    {
        $request->validate([
            'id_balita' => 'required|integer|exists:anak,id',
        ]);

        $history = DB::table('imunisasi as i')
            ->join('master_vaksin as mv', 'i.master_vaksin_id', '=', 'mv.id')
            ->select(
                DB::raw('CAST(i.id AS CHAR) as imunisasi_id'),
                'i.tanggal',
                'i.umur_bulan',
                'mv.nama_vaksin',
                'mv.keterangan'
            )
            ->where('i.anak_id', $request->id_balita)
            ->whereNotNull('i.tanggal')
            ->orderBy('i.tanggal', 'desc')
            ->get();

        return $this->successResponse(
            $history,
            $history->isEmpty()
                ? 'Anak ini belum memiliki riwayat imunisasi.'
                : 'Riwayat vaksin berhasil dimuat.'
        );
    }
}
