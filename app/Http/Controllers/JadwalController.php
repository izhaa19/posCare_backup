<?php

namespace App\Http\Controllers;

use App\Models\Jadwal;
use App\Services\FcmService;
use Carbon\Carbon;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;

class JadwalController extends Controller
{
    // Menampilkan halaman jadwal posyandu
    public function index()
    {
        return view('jadwal.index');
    }

    // Mengambil daftar jadwal berdasarkan layanan (balita/lansia), dikirim sebagai JSON ke frontend
    public function list(Request $request)
    {
        $layanan = $request->get('layanan', 'balita');
        $jadwal = Jadwal::where('layanan', $layanan)
            ->orderBy('tanggal', 'desc')->get()->map(fn($j) => [
            'id'             => $j->id,
            'nama_kegiatan'  => $j->nama_kegiatan,
            'jenis_kegiatan' => $j->jenis_kegiatan,
            // Format tanggal sebagai date string saja (tanpa timezone) agar Flutter parse dengan benar
            'tanggal'        => $j->tanggal ? \Carbon\Carbon::parse($j->tanggal)->format('Y-m-d') : null,
            'waktu_mulai'    => $j->waktu_mulai ? substr($j->waktu_mulai, 0, 5) : null,
            'lokasi'         => $j->lokasi,
            'keterangan'     => $j->keterangan,
            'status'         => $j->status ?? 'Terjadwal',
            'layanan'        => $j->layanan ?? 'balita',
            'is_posted'      => (bool) ($j->is_posted ?? false),
        ]);

        return response()->json(['success' => true, 'data' => $jadwal, 'schedules' => $jadwal]);
    }

    // Lihat detail satu jadwal berdasarkan ID
    public function show($id)
    {
        $jadwal = Jadwal::findOrFail($id);
        return response()->json(['success' => true, 'data' => $jadwal]);
    }

    // Simpan jadwal baru dengan validasi tanggal, waktu, dan cek konflik lokasi
    public function store(Request $request)
    {
        $data = $request->validate([
            'nama_kegiatan'  => 'required|string|max:100',
            'jenis_kegiatan' => 'nullable|in:Penimbangan,Imunisasi,Penyuluhan,Lainnya',
            'tanggal'        => 'required|date',
            'waktu_mulai'    => 'required|date_format:H:i',
            'lokasi'         => 'required|string|max:200',
            'keterangan'     => 'nullable|string',
            'status'         => 'nullable|in:Terjadwal,Selesai,Dibatalkan',
            'layanan'        => 'nullable|in:balita,lansia',
        ]);

        // Validasi 1: Tanggal tidak boleh di masa lalu
        if (Carbon::parse($data['tanggal'])->startOfDay()->lt(Carbon::today())) {
            return response()->json([
                'success' => false,
                'message' => 'Tanggal tidak boleh di masa lalu! Pilih hari ini atau masa depan.',
            ], 400);
        }

        // Validasi 2: Waktu operasional 07:00 - 17:00
        $jam = (int) explode(':', $data['waktu_mulai'])[0];
        if ($jam < 7 || $jam >= 17) {
            return response()->json([
                'success' => false,
                'message' => 'Waktu tidak realistis! Posyandu beroperasi antara jam 07:00 - 17:00.',
            ], 400);
        }

        // Validasi 3: Cek konflik jadwal (tanggal + lokasi + waktu overlap)
        $konflik = $this->cekKonflik($data['tanggal'], $data['waktu_mulai'], $data['lokasi']);
        if ($konflik) {
            return response()->json([
                'success'          => false,
                'message'          => 'KONFLIK JADWAL! Sudah ada jadwal lain di waktu dan lokasi yang sama.',
                'conflict_details' => $konflik,
            ], 409);
        }

        $data['created_by'] = Auth::id();
        $data['status']     = $data['status'] ?? 'Terjadwal';
        $data['layanan']    = $data['layanan'] ?? 'balita';
        $jadwal = Jadwal::create($data);

        // Kirim notifikasi FCM
        try {
            $fcm   = new FcmService();
            $tgl   = Carbon::parse($jadwal->tanggal)->format('d/m/Y');
            $waktu = substr($jadwal->waktu_mulai, 0, 5);
            $emoji = $jadwal->jenis_kegiatan === 'Imunisasi' ? '💉' : '📅';
            $title = "$emoji Jadwal {$jadwal->jenis_kegiatan} Baru!";
            $body  = "{$jadwal->nama_kegiatan} - {$tgl} pukul {$waktu} di {$jadwal->lokasi}";
            $fcm->saveNotifikasi($title, $body, strtolower($jadwal->jenis_kegiatan ?? 'jadwal'));
            $fcm->sendToAll($title, $body);
        } catch (\Exception $e) {
            \Log::warning('FCM store jadwal gagal: ' . $e->getMessage());
        }

        return response()->json(['success' => true, 'message' => 'Jadwal berhasil disimpan!', 'data' => $jadwal], 201);
    }

    // Edit jadwal yang sudah ada, validasi ulang tanggal dan cek konflik
    public function update(Request $request, $id)
    {
        $jadwal = Jadwal::findOrFail($id);
        $data   = $request->validate([
            'nama_kegiatan'  => 'sometimes|string|max:100',
            'jenis_kegiatan' => 'nullable|in:Penimbangan,Imunisasi,Penyuluhan,Lainnya',
            'tanggal'        => 'sometimes|date',
            'waktu_mulai'    => 'sometimes|date_format:H:i',
            'lokasi'         => 'sometimes|string|max:200',
            'keterangan'     => 'nullable|string',
            'status'         => 'nullable|in:Terjadwal,Selesai,Dibatalkan',
            'layanan'        => 'nullable|in:balita,lansia',
        ]);

        // Validasi tanggal tidak di masa lalu (jika diubah)
        if (isset($data['tanggal']) && Carbon::parse($data['tanggal'])->startOfDay()->lt(Carbon::today())) {
            return response()->json([
                'success' => false,
                'message' => 'Tanggal tidak boleh di masa lalu!',
            ], 400);
        }

        // Validasi waktu operasional (jika diubah)
        if (isset($data['waktu_mulai'])) {
            $jam = (int) explode(':', $data['waktu_mulai'])[0];
            if ($jam < 7 || $jam >= 17) {
                return response()->json([
                    'success' => false,
                    'message' => 'Waktu tidak realistis! Posyandu beroperasi antara jam 07:00 - 17:00.',
                ], 400);
            }
        }

        // Cek konflik (kecuali jadwal itu sendiri)
        $tanggal    = $data['tanggal']    ?? $jadwal->tanggal;
        $waktu      = $data['waktu_mulai'] ?? $jadwal->waktu_mulai;
        $lokasi     = $data['lokasi']     ?? $jadwal->lokasi;
        $konflik    = $this->cekKonflik($tanggal, $waktu, $lokasi, $id);
        if ($konflik) {
            return response()->json([
                'success'          => false,
                'message'          => 'KONFLIK JADWAL! Sudah ada jadwal lain di waktu dan lokasi yang sama.',
                'conflict_details' => $konflik,
            ], 409);
        }

        $jadwal->update($data);

        // Kirim notifikasi FCM update
        try {
            $fcm   = new FcmService();
            $tgl   = Carbon::parse($jadwal->tanggal)->format('d/m/Y');
            $waktu = substr($jadwal->waktu_mulai, 0, 5);
            $title = '📅 Jadwal Posyandu Diperbarui';
            $body  = "{$jadwal->nama_kegiatan} - {$tgl} pukul {$waktu} di {$jadwal->lokasi}";
            $fcm->saveNotifikasi($title, $body, 'jadwal');
            $fcm->sendToAll($title, $body);
        } catch (\Exception $e) {
            \Log::warning('FCM update jadwal gagal: ' . $e->getMessage());
        }

        return response()->json(['success' => true, 'message' => 'Jadwal berhasil diperbarui!']);
    }

    // Hapus jadwal dan kirim notifikasi pembatalan ke semua user
    public function destroy($id)
    {
        $jadwal = Jadwal::findOrFail($id);
        $namaKegiatan = $jadwal->nama_kegiatan;
        $tgl = Carbon::parse($jadwal->tanggal)->format('d/m/Y');
        $jadwal->delete();

        // Kirim notifikasi FCM hapus
        try {
            $fcm   = new FcmService();
            $title = '📅 Jadwal Dibatalkan';
            $body  = "{$namaKegiatan} - {$tgl} telah dibatalkan";
            $fcm->saveNotifikasi($title, $body, 'jadwal');
            $fcm->sendToAll($title, $body);
        } catch (\Exception $e) {
            \Log::warning('FCM destroy jadwal gagal: ' . $e->getMessage());
        }

        return response()->json(['success' => true, 'message' => 'Jadwal berhasil dihapus!']);
    }

    // Posting jadwal ke aplikasi mobile agar terlihat oleh user
    public function postMobile(Request $request)
    {
        $request->validate(['id' => 'required|integer']);
        $jadwal = Jadwal::findOrFail($request->id);

        // Cek sudah diposting
        if ($jadwal->is_posted) {
            return response()->json([
                'success' => false,
                'message' => 'Jadwal sudah diposting sebelumnya.',
                'data'    => ['already_posted' => true],
            ]);
        }

        $jadwal->update(['is_posted' => 1]);

        return response()->json([
            'success' => true,
            'message' => 'Jadwal berhasil diposting ke aplikasi mobile!',
            'data'    => [
                'jadwal_id'         => $jadwal->id,
                'notification_sent' => true,
                'notification'      => [
                    'title'   => 'Jadwal Posyandu Baru!',
                    'message' => $jadwal->nama_kegiatan . ' - ' . Carbon::parse($jadwal->tanggal)->format('d/m/Y') . ' pukul ' . substr($jadwal->waktu_mulai, 0, 5),
                    'lokasi'  => $jadwal->lokasi,
                ],
            ],
        ]);
    }

    // Cek apakah ada konflik jadwal di tanggal, waktu, dan lokasi yang sama
    private function cekKonflik(string $tanggal, string $waktu, string $lokasi, ?int $excludeId = null): ?array
    {
        $query = Jadwal::where('tanggal', $tanggal)
            ->where('lokasi', $lokasi)
            ->where('status', '!=', 'Dibatalkan');

        if ($excludeId) {
            $query->where('id', '!=', $excludeId);
        }

        $existing = $query->get();
        $newTime  = strtotime($waktu);
        $duration = 3 * 3600; // asumsi 3 jam per kegiatan

        foreach ($existing as $j) {
            $existTime = strtotime($j->waktu_mulai);
            $existEnd  = $existTime + $duration;
            $newEnd    = $newTime + $duration;

            $overlap = ($newTime >= $existTime && $newTime < $existEnd)
                || ($newEnd > $existTime && $newEnd <= $existEnd)
                || ($newTime <= $existTime && $newEnd >= $existEnd);

            if ($overlap) {
                return [
                    'existing_schedule' => $j->nama_kegiatan,
                    'existing_time'     => substr($j->waktu_mulai, 0, 5),
                    'location'          => $j->lokasi,
                    'date'              => $tanggal,
                    'suggestion'        => 'Pilih waktu atau lokasi yang berbeda',
                ];
            }
        }

        return null;
    }
}
