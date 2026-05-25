<?php

namespace App\Http\Controllers\Lansia;

use App\Http\Controllers\Controller;
use App\Models\Jadwal;
use App\Services\FcmService;
use Carbon\Carbon;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;

class LansiaJadwalController extends Controller
{
    // Menampilkan halaman jadwal lansia
    public function index()
    {
        return view('lansia.jadwal.index');
    }

    // Mengambil daftar jadwal lansia, filter per bulan untuk web atau rentang waktu untuk mobile
    public function list(Request $request)
    {
        // Jika ada parameter year/month (dari web), filter per bulan
        if ($request->has('year') || $request->has('month')) {
            $year  = $request->get('year', date('Y'));
            $month = $request->get('month', date('m'));

            $jadwal = Jadwal::where('layanan', 'lansia')
                ->whereYear('tanggal', $year)
                ->whereMonth('tanggal', $month)
                ->orderBy('tanggal')
                ->orderBy('waktu_mulai')
                ->get()
                ->map(fn($j) => $this->formatJadwal($j));

            return response()->json(['success' => true, 'data' => $jadwal]);
        }

        // Untuk mobile: ambil jadwal 30 hari ke belakang s/d 90 hari ke depan
        $from = now()->subDays(30)->startOfDay();
        $to   = now()->addDays(90)->endOfDay();

        $jadwal = Jadwal::where('layanan', 'lansia')
            ->whereBetween('tanggal', [$from, $to])
            ->orderBy('tanggal')
            ->orderBy('waktu_mulai')
            ->get()
            ->map(fn($j) => $this->formatJadwal($j));

        return response()->json([
            'success'   => true,
            'schedules' => $jadwal,   // key 'schedules' agar konsisten dengan jadwal balita
            'data'      => $jadwal,
        ]);
    }

    // Lihat detail satu jadwal lansia
    public function show($id)
    {
        $jadwal = Jadwal::where('layanan', 'lansia')->findOrFail($id);

        return response()->json([
            'success' => true,
            'data'    => $this->formatJadwal($jadwal),
        ]);
    }

    // Format data jadwal untuk response JSON
    private function formatJadwal(Jadwal $j): array
    {
        // Ambil tanggal dari kolom tanggal (kolom utama), fallback ke tanggal_kegiatan
        $tgl = $j->tanggal ?? $j->tanggal_kegiatan;
        $tglStr = $tgl instanceof \Carbon\Carbon
            ? $tgl->format('Y-m-d')
            : (is_string($tgl) ? substr($tgl, 0, 10) : null);

        return [
            'id'               => $j->id,
            'judul_kegiatan'   => $j->judul_kegiatan ?: $j->nama_kegiatan,
            'nama_kegiatan'    => $j->nama_kegiatan,
            'tanggal'          => $tglStr,
            'tanggal_kegiatan' => $tglStr,   // alias agar JS tidak perlu bedakan
            'waktu_mulai'      => substr($j->waktu_mulai ?? '', 0, 5),
            'lokasi'           => $j->lokasi,
            'keterangan'       => $j->keterangan,
            'status'           => $j->status,
            'layanan'          => $j->layanan,
        ];
    }

    // Simpan jadwal lansia baru dan kirim notifikasi FCM ke semua user
    public function store(Request $request)
    {
        $data = $request->validate([
            'judul_kegiatan'   => 'required|string|max:255',
            'tanggal_kegiatan' => 'required|date|after_or_equal:today',
            'waktu_mulai'      => 'required|date_format:H:i',
            'lokasi'           => 'nullable|string|max:255',
            'keterangan'       => 'nullable|string',
        ]);

        $jadwal = Jadwal::create([
            'judul_kegiatan'   => $data['judul_kegiatan'],
            'nama_kegiatan'    => $data['judul_kegiatan'],
            'tanggal_kegiatan' => $data['tanggal_kegiatan'],
            'tanggal'          => $data['tanggal_kegiatan'],
            'waktu_mulai'      => $data['waktu_mulai'],
            'lokasi'           => $data['lokasi'] ?? null,
            'keterangan'       => $data['keterangan'] ?? null,
            'layanan'          => 'lansia',
            'status'           => 'Terjadwal',
            'dibuat_oleh'      => Auth::id(),
            'created_by'       => Auth::id(),
        ]);

        // Kirim notifikasi FCM
        try {
            $fcm   = new FcmService();
            $tgl   = Carbon::parse($jadwal->tanggal)->format('d/m/Y');
            $waktu = substr($jadwal->waktu_mulai, 0, 5);
            $title = '🧓 Jadwal Posyandu Lansia Baru!';
            $body  = "{$jadwal->nama_kegiatan} - {$tgl} pukul {$waktu} di {$jadwal->lokasi}";
            $fcm->saveNotifikasi($title, $body, 'jadwal_lansia');
            $fcm->sendToAll($title, $body, ['type' => 'jadwal_lansia']);
        } catch (\Exception $e) {
            \Log::warning('FCM store jadwal lansia gagal: ' . $e->getMessage());
        }

        return response()->json([
            'success' => true,
            'message' => 'Jadwal berhasil ditambahkan!',
            'data'    => $jadwal,
        ], 201);
    }

    // Edit jadwal lansia yang sudah ada dan kirim notifikasi update
    public function update(Request $request, $id)
    {
        $jadwal = Jadwal::where('layanan', 'lansia')->findOrFail($id);

        $data = $request->validate([
            'judul_kegiatan'   => 'sometimes|string|max:255',
            'tanggal_kegiatan' => 'sometimes|date|after_or_equal:today',
            'waktu_mulai'      => 'sometimes|date_format:H:i',
            'lokasi'           => 'nullable|string|max:255',
            'keterangan'       => 'nullable|string',
        ]);

        $update = [];
        if (isset($data['judul_kegiatan'])) {
            $update['judul_kegiatan'] = $data['judul_kegiatan'];
            $update['nama_kegiatan']  = $data['judul_kegiatan'];
        }
        if (isset($data['tanggal_kegiatan'])) {
            $update['tanggal_kegiatan'] = $data['tanggal_kegiatan'];
            $update['tanggal']          = $data['tanggal_kegiatan'];
        }
        if (isset($data['waktu_mulai']))  $update['waktu_mulai'] = $data['waktu_mulai'];
        if (array_key_exists('lokasi', $data))     $update['lokasi']     = $data['lokasi'];
        if (array_key_exists('keterangan', $data)) $update['keterangan'] = $data['keterangan'];

        $jadwal->update($update);

        // Kirim notifikasi FCM
        try {
            $fcm   = new FcmService();
            $tgl   = Carbon::parse($jadwal->tanggal)->format('d/m/Y');
            $waktu = substr($jadwal->waktu_mulai, 0, 5);
            $title = '📝 Jadwal Posyandu Lansia Diperbarui';
            $body  = "{$jadwal->nama_kegiatan} - {$tgl} pukul {$waktu} di {$jadwal->lokasi}";
            $fcm->saveNotifikasi($title, $body, 'jadwal_lansia');
            $fcm->sendToAll($title, $body, ['type' => 'jadwal_lansia']);
        } catch (\Exception $e) {
            \Log::warning('FCM update jadwal lansia gagal: ' . $e->getMessage());
        }

        return response()->json([
            'success' => true,
            'message' => 'Jadwal berhasil diperbarui!',
            'data'    => $jadwal,
        ]);
    }

    // Hapus jadwal lansia dan kirim notifikasi pembatalan
    public function destroy($id)
    {
        $jadwal = Jadwal::where('layanan', 'lansia')->findOrFail($id);

        $namaKegiatan = $jadwal->nama_kegiatan;
        $tgl          = Carbon::parse($jadwal->tanggal)->format('d/m/Y');
        $waktu        = substr($jadwal->waktu_mulai, 0, 5);
        $lokasi       = $jadwal->lokasi;

        $jadwal->delete();

        // Kirim notifikasi FCM
        try {
            $fcm   = new FcmService();
            $title = '❌ Jadwal Posyandu Lansia Dibatalkan';
            $body  = "{$namaKegiatan} - {$tgl} pukul {$waktu} di {$lokasi}";
            $fcm->saveNotifikasi($title, $body, 'jadwal_lansia');
            $fcm->sendToAll($title, $body, ['type' => 'jadwal_lansia']);
        } catch (\Exception $e) {
            \Log::warning('FCM delete jadwal lansia gagal: ' . $e->getMessage());
        }

        return response()->json([
            'success' => true,
            'message' => 'Jadwal berhasil dihapus!',
        ]);
    }
}
