

<?php $__env->startSection('title', 'Jadwal Posyandu'); ?>

<?php $__env->startSection('styles'); ?>
<style>
    body { background: linear-gradient(135deg,#E8F4FF 0%,#D4E9FF 50%,#C5E2FF 100%) !important; }

    .main-card { background:#fff; border-radius:16px; padding:30px; box-shadow:0 4px 20px rgba(0,0,0,0.08); }
    .page-title { font-size:2rem; font-weight:700; color:#1E293B; margin-bottom:6px; }
    .page-subtitle { color:#64748B; font-size:1rem; margin-bottom:24px; }

    /* Tabs */
    .tab-nav { display:flex; gap:0; margin-bottom:28px; border-bottom:2px solid #E2E8F0; }
    .tab-btn { padding:12px 24px; border:none; background:none; font-size:0.95rem; font-weight:600;
               color:#64748B; cursor:pointer; border-bottom:3px solid transparent; margin-bottom:-2px;
               transition:all 0.2s; display:inline-flex; align-items:center; gap:8px; }
    .tab-btn.active { color:#246BCE; border-bottom-color:#246BCE; }
    .tab-btn:hover:not(.active) { color:#246BCE; }
    .tab-content { display:none; } .tab-content.active { display:block; animation:fadeIn 0.3s ease; }
    @keyframes fadeIn { from{opacity:0;transform:translateY(8px)} to{opacity:1;transform:translateY(0)} }

    /* Form section */
    .form-section { background:#fff; border-radius:12px; padding:28px; margin-bottom:28px;
                    box-shadow:0 2px 8px rgba(0,0,0,0.06); }
    .section-title { font-size:1.25rem; font-weight:700; color:#1E293B; margin-bottom:22px;
                     display:flex; align-items:center; gap:10px; }
    .section-title i { color:#246BCE; }
    .form-row { display:grid; grid-template-columns:1fr 1fr; gap:20px; margin-bottom:20px; }
    @media(max-width:768px){ .form-row{ grid-template-columns:1fr; } }
    .form-group { display:flex; flex-direction:column; gap:6px; }
    .form-group label { font-weight:600; color:#374151; font-size:0.9rem; }
    .form-group input, .form-group select, .form-group textarea {
        padding:11px 14px; border:1px solid #E2E8F0; border-radius:8px;
        font-size:0.95rem; color:#1F2937; transition:all 0.2s; background:#fff; width:100%; }
    .form-group input:focus, .form-group select:focus, .form-group textarea:focus {
        outline:none; border-color:#246BCE; box-shadow:0 0 0 3px rgba(36,107,206,0.1); }
    .form-group textarea { resize:vertical; min-height:100px; }
    .form-actions { display:flex; gap:14px; margin-top:22px; }
    .error-hint { color:#EF4444; font-size:12px; display:none; margin-top:4px; }

    /* Buttons */
    .btn { padding:10px 22px; border:none; border-radius:8px; font-size:0.9rem; font-weight:600;
           cursor:pointer; transition:all 0.2s; display:inline-flex; align-items:center; gap:7px; }
    .btn:hover { transform:translateY(-1px); box-shadow:0 4px 12px rgba(0,0,0,0.15); }
    .btn-success { background:#10B981; color:#fff; } .btn-success:hover { background:#059669; }
    .btn-secondary { background:#F3F4F6; color:#4B5563; } .btn-secondary:hover { background:#E5E7EB; transform:none; box-shadow:none; }
    .btn-primary { background:#246BCE; color:#fff; } .btn-primary:hover { background:#1D58A8; }
    .btn-danger  { background:#EF4444; color:#fff; } .btn-danger:hover  { background:#DC2626; }
    .btn-sm { padding:7px 14px; font-size:0.82rem; }

    /* Jadwal cards */
    .jadwal-grid { display:grid; grid-template-columns:repeat(auto-fill,minmax(340px,1fr)); gap:20px; margin-top:8px; }
    .jadwal-card { background:#fff; border-radius:12px; padding:20px; border-left:4px solid #10B981;
                   box-shadow:0 2px 8px rgba(0,0,0,0.07); transition:all 0.3s ease; }
    .jadwal-card:hover { transform:translateY(-2px); box-shadow:0 6px 16px rgba(0,0,0,0.12); }
    .jadwal-card.imunisasi { border-left-color:#246BCE; }
    .jadwal-card.selesai   { border-left-color:#6B7280; }
    .jadwal-card.dibatalkan{ border-left-color:#EF4444; }

    .jadwal-status-badge { display:inline-flex; align-items:center; gap:5px; padding:4px 12px;
                           border-radius:20px; font-size:0.72rem; font-weight:700; text-transform:uppercase;
                           margin-bottom:10px; }
    .badge-terjadwal  { background:#10B981; color:#fff; }
    .badge-selesai    { background:#6B7280; color:#fff; }
    .badge-dibatalkan { background:#EF4444; color:#fff; }

    .jadwal-title { font-size:1.05rem; font-weight:700; color:#1E293B; margin-bottom:14px; }
    .jadwal-info  { display:flex; flex-direction:column; gap:8px; margin-bottom:16px; }
    .info-row { display:flex; align-items:flex-start; gap:10px; color:#4B5563; font-size:0.9rem; }
    .info-row i { color:#246BCE; width:16px; flex-shrink:0; margin-top:2px; }
    .keterangan-box { background:#FEF3C7; border-radius:8px; padding:10px 12px; margin-top:8px; }
    .keterangan-box i { color:#F59E0B !important; }
    .keterangan-box span { color:#78350F; font-size:0.88rem; line-height:1.5; }
    .keterangan-label { font-weight:700; color:#92400E; display:block; margin-bottom:3px; font-size:0.82rem; }

    .jadwal-actions { display:flex; gap:10px; margin-top:16px; }
    .jadwal-actions .btn { flex:1; justify-content:center; }

    /* Empty state */
    .empty-state { text-align:center; padding:50px 20px; color:#94A3B8; grid-column:1/-1; }
    .empty-state i { font-size:3.5rem; margin-bottom:16px; display:block; }
    .empty-state h3 { color:#64748B; margin-bottom:8px; }

    /* Toast */
    #toast { position:fixed; top:20px; right:20px; z-index:9999; display:flex; flex-direction:column; gap:8px; }
    .toast-item { padding:13px 18px; border-radius:10px; color:#fff; font-size:14px; font-weight:600;
                  box-shadow:0 4px 16px rgba(0,0,0,0.15); animation:slideInRight 0.3s ease;
                  display:flex; align-items:center; gap:10px; min-width:260px; }
    @keyframes slideInRight { from{opacity:0;transform:translateX(100%)} to{opacity:1;transform:translateX(0)} }
    .toast-success { background:#10B981; } .toast-error { background:#EF4444; } .toast-warning { background:#F59E0B; }

    /* Modal */
    .modal-overlay { display:none; position:fixed; inset:0; background:rgba(0,0,0,0.5);
                     backdrop-filter:blur(4px); z-index:1000; align-items:center; justify-content:center; }
    .modal-overlay.active { display:flex; }
    .modal-box { background:#fff; border-radius:16px; padding:28px; width:90%; max-width:480px;
                 box-shadow:0 20px 60px rgba(0,0,0,0.2); animation:slideUp 0.3s ease; }
    @keyframes slideUp { from{opacity:0;transform:translateY(20px)} to{opacity:1;transform:translateY(0)} }
    .modal-header { display:flex; justify-content:space-between; align-items:center;
                    margin-bottom:18px; padding-bottom:14px; border-bottom:2px solid #E5E7EB; }
    .modal-title { font-size:1.15rem; font-weight:700; color:#1E3A5F; }
    .modal-close { background:none; border:none; font-size:22px; color:#9CA3AF; cursor:pointer;
                   width:34px; height:34px; border-radius:50%; display:flex; align-items:center; justify-content:center; }
    .modal-close:hover { background:#FEE2E2; color:#EF4444; }
</style>
<?php $__env->stopSection(); ?>

<?php $__env->startSection('content'); ?>
<div id="toast"></div>

<div class="main-card">
    
    <div>
        <h1 class="page-title">Jadwal Bulanan Posyandu/Imunisasi</h1>
        <p class="page-subtitle">Kelola jadwal dan tracking imunisasi anak</p>
    </div>

    
    <div class="tab-nav">
        <button class="tab-btn active" id="tabBtnJadwal" onclick="switchTab('jadwal')">
            <i class="fas fa-calendar-alt"></i> Jadwal Bulanan Posyandu
        </button>
        <button class="tab-btn" id="tabBtnImunisasi" onclick="switchTab('imunisasi')">
            <i class="fas fa-syringe"></i> Jadwal Imunisasi
        </button>
    </div>

    
    <div id="tab-jadwal" class="tab-content active">

        
        <div class="form-section">
            <h2 class="section-title"><i class="fas fa-calendar-plus"></i> Buat Jadwal Bulanan Posyandu Baru</h2>
            <form id="formJadwal" onsubmit="submitJadwal(event)">
                <input type="hidden" id="jadwalId">
                <div class="form-row">
                    <div class="form-group">
                        <label>Nama Kegiatan <span style="color:red">*</span></label>
                        <input type="text" id="namaKegiatan" placeholder="Contoh: Posyandu Rutin Bulan November" required oninvalid="this.setCustomValidity('Nama kegiatan wajib diisi')" oninput="this.setCustomValidity('')">
                    </div>
                    <div class="form-group">
                        <label>Tanggal <span style="color:red">*</span></label>
                        <input type="date" id="tanggalJadwal" required oninvalid="this.setCustomValidity('Tanggal wajib diisi')" oninput="this.setCustomValidity('')">
                        <small class="error-hint" id="errorTanggal">❌ Tanggal tidak boleh di masa lalu!</small>
                    </div>
                </div>
                <div class="form-row">
                    <div class="form-group">
                        <label>Waktu Mulai <span style="color:red">*</span></label>
                        <input type="text" id="waktuJadwal" placeholder="Contoh: 08:00 atau 14:30" maxlength="5" pattern="^([01]\d|2[0-3]):[0-5]\d$" required oninvalid="this.setCustomValidity('Waktu mulai wajib diisi (format: HH:MM)')" oninput="this.setCustomValidity(''); formatWaktuInput(this)" autocomplete="off" style="letter-spacing:2px;font-size:16px;font-family:monospace;">
                        <small style="color:#6B7280; font-size:12px;">Jam operasional: 07:00 – 17:00 WIB</small>
                    </div>
                    <div class="form-group">
                        <label>Lokasi <span style="color:red">*</span></label>
                        <select id="lokasiJadwal" required oninvalid="this.setCustomValidity('Lokasi wajib dipilih')" oninput="this.setCustomValidity('')">
                            <option value="">-- Pilih Lokasi Posyandu --</option>
                            <option>Posyandu Sedap Malam di Ds. Bagorwetan 1</option>
                            <option>Posyandu Kenanga di Ds. Bagorwetan 2</option>
                            <option>Posyandu Anggrek di Dsn. Padasan</option>
                            <option>Posyandu Teratai di Dsn. Ngronggo</option>
                            <option>Posyandu Flamboyan di Dsn. Jogolewon</option>
                        </select>
                    </div>
                </div>
                <div class="form-group">
                    <label>Keterangan &amp; Catatan Khusus</label>
                    <textarea id="keteranganJadwal" placeholder="Catatan tambahan untuk jadwal ini..."></textarea>
                </div>
                <div class="form-actions">
                    <button type="submit" class="btn btn-success" id="btnSubmitJadwal">
                        <i class="fas fa-check-circle"></i> Buat Jadwal
                    </button>
                    <button type="button" class="btn btn-secondary" onclick="resetFormJadwal()">
                        <i class="fas fa-times"></i> Cancel / Reset
                    </button>
                </div>
            </form>
        </div>

        
        <div class="form-section">
            <h2 class="section-title"><i class="fas fa-list"></i> Daftar Jadwal Bulanan Posyandu</h2>
            <div class="jadwal-grid" id="jadwalCardsContainer">
                <div class="empty-state">
                    <i class="fas fa-spinner fa-spin"></i>
                    <p>Memuat data...</p>
                </div>
            </div>
        </div>
    </div>

    
    <div id="tab-imunisasi" class="tab-content">

        
        <div class="form-section">
            <h2 class="section-title"><i class="fas fa-calendar-plus"></i> Buat Jadwal Imunisasi Baru</h2>
            <form id="formImunisasi" onsubmit="submitImunisasi(event)">
                <input type="hidden" id="imunisasiId">
                <div class="form-row">
                    <div class="form-group">
                        <label>Tanggal <span style="color:red">*</span></label>
                        <input type="date" id="tanggalImunisasi" required oninvalid="this.setCustomValidity('Tanggal wajib diisi')" oninput="this.setCustomValidity('')">
                        <small class="error-hint" id="errorTanggalImunisasi">❌ Tanggal tidak boleh di masa lalu!</small>
                    </div>
                    <div class="form-group">
                        <label>Waktu Mulai <span style="color:red">*</span></label>
                        <input type="text" id="waktuImunisasi" placeholder="Contoh: 08:00 atau 14:30" maxlength="5" pattern="^([01]\d|2[0-3]):[0-5]\d$" required oninvalid="this.setCustomValidity('Waktu mulai wajib diisi (format: HH:MM)')" oninput="this.setCustomValidity(''); formatWaktuInput(this)" autocomplete="off" style="letter-spacing:2px;font-size:16px;font-family:monospace;">
                        <small style="color:#6B7280; font-size:12px;">Jam operasional: 07:00 – 17:00 WIB</small>
                    </div>
                </div>
                <div class="form-row">
                    <div class="form-group">
                        <label>Jenis Imunisasi <span style="color:red">*</span></label>
                        <select id="jenisImunisasi" required oninvalid="this.setCustomValidity('Jenis imunisasi wajib dipilih')" oninput="this.setCustomValidity('')">
                            <option value="">-- Pilih Jenis Imunisasi --</option>
                        </select>
                    </div>
                    <div class="form-group">
                        <label>Lokasi <span style="color:red">*</span></label>
                        <select id="lokasiImunisasi" required oninvalid="this.setCustomValidity('Lokasi wajib dipilih')" oninput="this.setCustomValidity('')">
                            <option value="">-- Pilih Lokasi Posyandu --</option>
                            <option>Posyandu Sedap Malam di Ds. Bagorwetan 1</option>
                            <option>Posyandu Kenanga di Ds. Bagorwetan 2</option>
                            <option>Posyandu Anggrek di Dsn. Padasan</option>
                            <option>Posyandu Teratai di Dsn. Ngronggo</option>
                            <option>Posyandu Flamboyan di Dsn. Jogolewon</option>
                        </select>
                    </div>
                </div>
                <div class="form-group">
                    <label>Keterangan &amp; Catatan Khusus</label>
                    <textarea id="keteranganImunisasi" placeholder="Catatan tambahan untuk jadwal ini..."></textarea>
                </div>
                <div class="form-actions">
                    <button type="submit" class="btn btn-success" id="btnSubmitImunisasi">
                        <i class="fas fa-check-circle"></i> Buat Jadwal
                    </button>
                    <button type="button" class="btn btn-secondary" onclick="resetFormImunisasi()">
                        <i class="fas fa-times"></i> Cancel / Reset
                    </button>
                </div>
            </form>
        </div>

        
        <div class="form-section">
            <h2 class="section-title"><i class="fas fa-list"></i> Daftar Jadwal Imunisasi</h2>
            <div class="jadwal-grid" id="imunisasiCardsContainer">
                <div class="empty-state">
                    <i class="fas fa-spinner fa-spin"></i>
                    <p>Memuat data...</p>
                </div>
            </div>
        </div>
    </div>
</div>


<div class="modal-overlay" id="modalHapus">
    <div class="modal-box">
        <div class="modal-header">
            <h3 class="modal-title" style="color:#EF4444;"><i class="fas fa-trash"></i> Hapus Jadwal</h3>
            <button class="modal-close" onclick="closeModal('modalHapus')">&times;</button>
        </div>
        <p style="color:#374151;margin-bottom:20px;">Apakah Anda yakin ingin menghapus jadwal <strong id="hapusNama"></strong>? Data akan dihapus secara permanen.</p>
        <div style="display:flex;gap:10px;justify-content:flex-end;">
            <button class="btn btn-danger" id="btnKonfirmasiHapus"><i class="fas fa-trash"></i> Ya, Hapus</button>
            <button class="btn btn-secondary" onclick="closeModal('modalHapus')">Batal</button>
        </div>
    </div>
</div>
<?php $__env->stopSection(); ?>

<?php $__env->startSection('scripts'); ?>
<script>
let hapusId = null;
let allJadwal = [];
let allImunisasi = [];

// ── Helpers ────────────────────────────────────────────────
function toast(msg, type = 'success') {
    const icons = { success:'check-circle', error:'times-circle', warning:'exclamation-triangle' };
    const el = document.createElement('div');
    el.className = `toast-item toast-${type}`;
    el.innerHTML = `<i class="fas fa-${icons[type]||'info-circle'}"></i> ${msg}`;
    document.getElementById('toast').appendChild(el);
    setTimeout(() => el.remove(), 4000);
}
function openModal(id)  { document.getElementById(id).classList.add('active'); }
function closeModal(id) { document.getElementById(id).classList.remove('active'); }

function formatTgl(d) {
    if (!d) return '-';
    const dt = new Date(d);
    return dt.toLocaleDateString('id-ID', { day:'2-digit', month:'short', year:'numeric' });
}

function formatWaktu(w) {
    if (!w) return '-';
    const [jam, menit] = w.split(':');
    return `${jam}:${menit} WIB`;
}

function formatWaktuInput(el) {
    let val = el.value.replace(/[^0-9]/g, '');
    if (val.length > 4) val = val.substring(0, 4);
    if (val.length >= 3) {
        val = val.substring(0, 2) + ':' + val.substring(2);
    }
    el.value = val;
}

// ── Tab switching ──────────────────────────────────────────
function switchTab(tab) {
    ['jadwal','imunisasi'].forEach(t => {
        document.getElementById('tab-' + t).classList.toggle('active', t === tab);
        document.getElementById('tabBtn' + t.charAt(0).toUpperCase() + t.slice(1)).classList.toggle('active', t === tab);
    });
}

// ── Build card HTML ────────────────────────────────────────
function buildCard(j, isImunisasi = false) {
    const status = j.status || 'Terjadwal';
    const badgeClass = status === 'Terjadwal' ? 'badge-terjadwal' : status === 'Selesai' ? 'badge-selesai' : 'badge-dibatalkan';
    const cardClass  = isImunisasi ? 'imunisasi' : (status === 'Selesai' ? 'selesai' : status === 'Dibatalkan' ? 'dibatalkan' : '');
    const icon       = isImunisasi ? '💉' : '✅';

    const keteranganHtml = j.keterangan ? `
        <div class="info-row keterangan-box">
            <i class="fas fa-sticky-note"></i>
            <span><span class="keterangan-label">📝 Catatan:</span>${j.keterangan}</span>
        </div>` : '';

    return `
        <div class="jadwal-card ${cardClass}" id="card-${j.id}">
            <span class="jadwal-status-badge ${badgeClass}">${icon} ${status}</span>
            <h3 class="jadwal-title">${j.nama_kegiatan}</h3>
            <div class="jadwal-info">
                <div class="info-row"><i class="fas fa-calendar"></i><span>${formatTgl(j.tanggal)}</span></div>
                <div class="info-row"><i class="fas fa-clock"></i><span>${formatWaktu(j.waktu_mulai)}</span></div>
                <div class="info-row"><i class="fas fa-map-marker-alt"></i><span>${j.lokasi || '-'}</span></div>
                ${keteranganHtml}
            </div>
            <div class="jadwal-actions">
                <button class="btn btn-primary btn-sm" onclick='openEdit(${JSON.stringify(j)}, ${isImunisasi})'>
                    <i class="fas fa-edit"></i> Edit
                </button>
                <button class="btn btn-danger btn-sm" onclick="confirmHapus(${j.id}, '${j.nama_kegiatan.replace(/'/g,"\\'")}')">
                    <i class="fas fa-trash"></i> Hapus
                </button>
            </div>
        </div>`;
}

// ── Load data ──────────────────────────────────────────────
async function loadJadwal() {
    try {
        const res  = await fetch('<?php echo e(route("jadwal.list")); ?>?layanan=balita', {
            headers: { 'X-CSRF-TOKEN': CSRF_TOKEN, 'Accept': 'application/json' },
            credentials: 'same-origin'
        });
        const data = await res.json();
        const list = data.data || [];

        allJadwal    = list.filter(j => j.jenis_kegiatan !== 'Imunisasi');
        allImunisasi = list.filter(j => j.jenis_kegiatan === 'Imunisasi');

        renderCards();
    } catch (e) {
        toast('Gagal memuat data jadwal', 'error');
    }
}

function renderCards() {
    const jadwalEl    = document.getElementById('jadwalCardsContainer');
    const imunisasiEl = document.getElementById('imunisasiCardsContainer');

    jadwalEl.innerHTML = allJadwal.length
        ? allJadwal.map(j => buildCard(j, false)).join('')
        : `<div class="empty-state"><i class="fas fa-calendar-times"></i><h3>Belum Ada Jadwal</h3><p>Buat jadwal baru menggunakan form di atas</p></div>`;

    imunisasiEl.innerHTML = allImunisasi.length
        ? allImunisasi.map(j => buildCard(j, true)).join('')
        : `<div class="empty-state"><i class="fas fa-syringe"></i><h3>Belum Ada Jadwal Imunisasi</h3><p>Buat jadwal imunisasi baru menggunakan form di atas</p></div>`;
}

// ── Load vaksin untuk dropdown ─────────────────────────────
async function loadVaksin() {
    try {
        const res  = await fetch('<?php echo e(route("vaksin.list")); ?>', {
            headers: { 'X-CSRF-TOKEN': CSRF_TOKEN, 'Accept': 'application/json' },
            credentials: 'same-origin'
        });
        const data = await res.json();
        const sel  = document.getElementById('jenisImunisasi');
        (data.data || []).forEach(v => {
            const opt = document.createElement('option');
            opt.value = v.nama_vaksin;
            opt.textContent = v.nama_vaksin;
            sel.appendChild(opt);
        });
    } catch (e) {}
}

// ── Submit Jadwal Posyandu ─────────────────────────────────
async function submitJadwal(e) {
    e.preventDefault();
    const id     = document.getElementById('jadwalId').value;
    const isEdit = !!id;
    const btn    = document.getElementById('btnSubmitJadwal');

    // Validasi tanggal
    const tgl = document.getElementById('tanggalJadwal').value;
    const errTgl = document.getElementById('errorTanggal');
    if (!isEdit && tgl && new Date(tgl) < new Date(new Date().toDateString())) {
        errTgl.style.display = 'block'; return;
    }
    errTgl.style.display = 'none';

    // Validasi format waktu
    const waktu = document.getElementById('waktuJadwal').value;
    const waktuRegex = /^([01]?[0-9]|2[0-3]):[0-5][0-9]$/;
    if (!waktuRegex.test(waktu)) {
        toast('Format waktu tidak valid. Gunakan format HH:MM (contoh: 08:30)', 'warning');
        return;
    }

    btn.disabled = true; btn.innerHTML = '<i class="fas fa-spinner fa-spin"></i> Menyimpan...';

    const body = {
        nama_kegiatan:  document.getElementById('namaKegiatan').value,
        jenis_kegiatan: 'Penimbangan',
        tanggal:        tgl,
        waktu_mulai:    waktu,
        lokasi:         document.getElementById('lokasiJadwal').value,
        keterangan:     document.getElementById('keteranganJadwal').value,
        status:         'Terjadwal',
        layanan:        'balita',
    };

    try {
        const res  = await fetch(isEdit ? `/web/jadwal/${id}` : '/web/jadwal', {
            method:  isEdit ? 'PUT' : 'POST',
            headers: { 'Content-Type':'application/json', 'X-CSRF-TOKEN':CSRF_TOKEN, 'Accept':'application/json' },
            credentials: 'same-origin',
            body: JSON.stringify(body),
        });
        const data = await res.json();
        if (data.success) {
            toast(data.message || (isEdit ? 'Jadwal diperbarui!' : 'Jadwal berhasil dibuat!'), 'success');
            resetFormJadwal();
            loadJadwal();
        } else {
            toast(data.message || 'Gagal menyimpan', 'error');
        }
    } catch (err) { toast('Koneksi gagal', 'error'); }
    finally {
        btn.disabled = false;
        btn.innerHTML = '<i class="fas fa-check-circle"></i> ' + (isEdit ? 'Simpan Perubahan' : 'Buat Jadwal');
    }
}

// ── Submit Jadwal Imunisasi ────────────────────────────────
async function submitImunisasi(e) {
    e.preventDefault();
    const id     = document.getElementById('imunisasiId').value;
    const isEdit = !!id;
    const btn    = document.getElementById('btnSubmitImunisasi');

    const tgl = document.getElementById('tanggalImunisasi').value;
    const errTgl = document.getElementById('errorTanggalImunisasi');
    if (!isEdit && tgl && new Date(tgl) < new Date(new Date().toDateString())) {
        errTgl.style.display = 'block'; return;
    }
    errTgl.style.display = 'none';

    // Validasi format waktu
    const waktu = document.getElementById('waktuImunisasi').value;
    const waktuRegex = /^([01]?[0-9]|2[0-3]):[0-5][0-9]$/;
    if (!waktuRegex.test(waktu)) {
        toast('Format waktu tidak valid. Gunakan format HH:MM (contoh: 08:30)', 'warning');
        return;
    }

    btn.disabled = true; btn.innerHTML = '<i class="fas fa-spinner fa-spin"></i> Menyimpan...';

    const jenisVal = document.getElementById('jenisImunisasi').value;
    const body = {
        nama_kegiatan:  jenisVal ? `Imunisasi ${jenisVal}` : 'Jadwal Imunisasi',
        jenis_kegiatan: 'Imunisasi',
        tanggal:        tgl,
        waktu_mulai:    waktu,
        lokasi:         document.getElementById('lokasiImunisasi').value,
        keterangan:     document.getElementById('keteranganImunisasi').value,
        status:         'Terjadwal',
        layanan:        'balita',
    };

    try {
        const res  = await fetch(isEdit ? `/web/jadwal/${id}` : '/web/jadwal', {
            method:  isEdit ? 'PUT' : 'POST',
            headers: { 'Content-Type':'application/json', 'X-CSRF-TOKEN':CSRF_TOKEN, 'Accept':'application/json' },
            credentials: 'same-origin',
            body: JSON.stringify(body),
        });
        const data = await res.json();
        if (data.success) {
            toast(data.message || (isEdit ? 'Jadwal diperbarui!' : 'Jadwal imunisasi berhasil dibuat!'), 'success');
            resetFormImunisasi();
            loadJadwal();
        } else {
            toast(data.message || 'Gagal menyimpan', 'error');
        }
    } catch (err) { toast('Koneksi gagal', 'error'); }
    finally {
        btn.disabled = false;
        btn.innerHTML = '<i class="fas fa-check-circle"></i> ' + (isEdit ? 'Simpan Perubahan' : 'Buat Jadwal');
    }
}

// ── Edit ───────────────────────────────────────────────────
function openEdit(j, isImunisasi) {
    if (isImunisasi) {
        switchTab('imunisasi');
        document.getElementById('imunisasiId').value          = j.id;
        document.getElementById('tanggalImunisasi').value     = j.tanggal;
        document.getElementById('waktuImunisasi').value       = j.waktu_mulai;
        document.getElementById('lokasiImunisasi').value      = j.lokasi;
        document.getElementById('keteranganImunisasi').value  = j.keterangan || '';
        // Set jenis imunisasi dari nama_kegiatan
        const jenisMatch = j.nama_kegiatan.replace('Imunisasi ', '');
        const sel = document.getElementById('jenisImunisasi');
        for (let opt of sel.options) { if (opt.value === jenisMatch) { sel.value = jenisMatch; break; } }
        document.getElementById('btnSubmitImunisasi').innerHTML = '<i class="fas fa-check-circle"></i> Simpan Perubahan';
        document.querySelector('#formImunisasi .section-title, #tab-imunisasi .section-title');
        window.scrollTo({ top: document.getElementById('tab-imunisasi').offsetTop - 80, behavior: 'smooth' });
    } else {
        switchTab('jadwal');
        document.getElementById('jadwalId').value        = j.id;
        document.getElementById('namaKegiatan').value    = j.nama_kegiatan;
        document.getElementById('tanggalJadwal').value   = j.tanggal;
        document.getElementById('waktuJadwal').value     = j.waktu_mulai;
        document.getElementById('lokasiJadwal').value    = j.lokasi;
        document.getElementById('keteranganJadwal').value= j.keterangan || '';
        document.getElementById('btnSubmitJadwal').innerHTML = '<i class="fas fa-check-circle"></i> Simpan Perubahan';
        window.scrollTo({ top: 0, behavior: 'smooth' });
    }
}

// ── Reset forms ────────────────────────────────────────────
function resetFormJadwal() {
    const today = new Date().toISOString().split('T')[0];
    document.getElementById('formJadwal').reset();
    document.getElementById('jadwalId').value = '';
    document.getElementById('tanggalJadwal').min = today;
    document.getElementById('btnSubmitJadwal').innerHTML = '<i class="fas fa-check-circle"></i> Buat Jadwal';
    document.getElementById('errorTanggal').style.display = 'none';
}
function resetFormImunisasi() {
    const today = new Date().toISOString().split('T')[0];
    document.getElementById('formImunisasi').reset();
    document.getElementById('imunisasiId').value = '';
    document.getElementById('tanggalImunisasi').min = today;
    document.getElementById('btnSubmitImunisasi').innerHTML = '<i class="fas fa-check-circle"></i> Buat Jadwal';
    document.getElementById('errorTanggalImunisasi').style.display = 'none';
}

// ── Hapus ──────────────────────────────────────────────────
function confirmHapus(id, nama) {
    hapusId = id;
    document.getElementById('hapusNama').textContent = nama;
    openModal('modalHapus');
}

document.getElementById('btnKonfirmasiHapus').addEventListener('click', async () => {
    if (!hapusId) return;
    const btn = document.getElementById('btnKonfirmasiHapus');
    btn.disabled = true; btn.innerHTML = '<i class="fas fa-spinner fa-spin"></i> Menghapus...';
    try {
        const res  = await fetch(`/web/jadwal/${hapusId}`, {
            method: 'DELETE',
            headers: { 'X-CSRF-TOKEN': CSRF_TOKEN, 'Accept': 'application/json' },
            credentials: 'same-origin'
        });
        const data = await res.json();
        if (data.success) {
            toast('Jadwal berhasil dihapus!', 'success');
            closeModal('modalHapus');
            loadJadwal();
        } else { toast(data.message || 'Gagal menghapus', 'error'); }
    } catch (err) { toast('Koneksi gagal', 'error'); }
    finally { btn.disabled = false; btn.innerHTML = '<i class="fas fa-trash"></i> Ya, Hapus'; hapusId = null; }
});

document.querySelectorAll('.modal-overlay').forEach(m => {
    m.addEventListener('click', e => { if (e.target === m) m.classList.remove('active'); });
});

// ── Init ───────────────────────────────────────────────────
document.addEventListener('DOMContentLoaded', function() {
    // Set min tanggal = hari ini agar tanggal lalu tidak bisa dipilih
    const today = new Date().toISOString().split('T')[0];
    document.getElementById('tanggalJadwal').min    = today;
    document.getElementById('tanggalImunisasi').min = today;

    loadJadwal();
    loadVaksin();

    const params = new URLSearchParams(window.location.search);
    if (params.get('action') === 'buat') {
        window.scrollTo({ top: 0, behavior: 'smooth' });
    }
});
</script>
<?php $__env->stopSection(); ?>

<?php echo $__env->make('layouts.app', \Illuminate\Support\Arr::except(get_defined_vars(), ['__data', '__path']))->render(); ?><?php /**PATH D:\TUGAS IZHA\SEMESTER 4\PROJECT WEB\poscare_laravel\resources\views/jadwal/index.blade.php ENDPATH**/ ?>