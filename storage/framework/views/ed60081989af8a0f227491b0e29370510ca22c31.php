

<?php $__env->startSection('title', 'Data Anak'); ?>

<?php $__env->startSection('styles'); ?>
<style>
    body { background: linear-gradient(135deg,#E8F4FF 0%,#D4E9FF 50%,#C5E2FF 100%) !important; }
    .container { max-width:1340px; margin:0 auto; padding:16px 20px; }
    .card { background:#fff; border-radius:16px; padding:20px; box-shadow:0 6px 24px rgba(16,24,40,0.06); margin-bottom:24px; }
    .page-title { font-size:28px; font-weight:700; color:#1E3A5F; margin-bottom:4px; }
    .page-subtitle { font-size:14px; color:#64748B; margin-bottom:24px; }

    /* Tabs */
    .tab-nav { display:flex; gap:8px; margin-bottom:20px; border-bottom:2px solid #E5E7EB; padding-bottom:0; }
    .tab-btn { padding:10px 20px; border:none; background:none; font-size:14px; font-weight:600; color:#64748B; cursor:pointer; border-bottom:3px solid transparent; margin-bottom:-2px; transition:all 0.2s; border-radius:8px 8px 0 0; }
    .tab-btn.active { color:#246BCE; border-bottom-color:#246BCE; background:rgba(36,107,206,0.05); }
    .tab-btn:hover:not(.active) { color:#246BCE; background:rgba(36,107,206,0.03); }
    .tab-content { display:none; } .tab-content.active { display:block; }

    /* Search & Filter */
    .search-bar { display:flex; gap:12px; margin-bottom:16px; align-items:center; flex-wrap:wrap; }
    .search-input { flex:1; min-width:200px; padding:10px 16px 10px 40px; border:2px solid #E5E7EB; border-radius:10px; font-size:14px; transition:all 0.2s; }
    .search-input:focus { outline:none; border-color:#246BCE; box-shadow:0 0 0 3px rgba(36,107,206,0.1); }
    .search-wrapper { position:relative; flex:1; }
    .search-icon { position:absolute; left:12px; top:50%; transform:translateY(-50%); color:#9CA3AF; }

    /* Table */
    .table-wrapper { overflow-x:auto; }
    table { width:100%; border-collapse:collapse; font-size:14px; }
    thead th { background:#F8FAFC; padding:12px 16px; text-align:left; font-weight:600; color:#4A6FA3; border-bottom:2px solid #E5E7EB; white-space:nowrap; }
    tbody td { padding:12px 16px; border-bottom:1px solid #F1F5F9; color:#374151; vertical-align:middle; }
    tbody tr:hover { background:#F8FAFC; }
    .badge { display:inline-block; padding:3px 10px; border-radius:20px; font-size:12px; font-weight:600; }
    .badge-success { background:#D1FAE5; color:#065F46; }
    .badge-warning { background:#FEF3C7; color:#92400E; }
    .badge-danger  { background:#FEE2E2; color:#991B1B; }
    .badge-info    { background:#DBEAFE; color:#1E40AF; }
    .badge-secondary { background:#F3F4F6; color:#374151; }

    /* Buttons */
    .btn { padding:8px 16px; border:none; border-radius:8px; font-size:13px; font-weight:600; cursor:pointer; transition:all 0.2s; display:inline-flex; align-items:center; gap:6px; }
    .btn-primary { background:#246BCE; color:#fff; } .btn-primary:hover { background:#1D58A8; }
    .btn-success { background:#10B981; color:#fff; } .btn-success:hover { background:#059669; }
    .btn-warning { background:#F59E0B; color:#fff; } .btn-warning:hover { background:#D97706; }
    .btn-danger  { background:#EF4444; color:#fff; } .btn-danger:hover  { background:#DC2626; }
    .btn-sm { padding:5px 10px; font-size:12px; }
    .btn-outline { background:transparent; border:2px solid #246BCE; color:#246BCE; } .btn-outline:hover { background:#246BCE; color:#fff; }

    /* Form */
    .form-grid { display:grid; grid-template-columns:repeat(2,1fr); gap:16px; }
    @media(max-width:768px){ .form-grid{ grid-template-columns:1fr; } }
    .form-group { display:flex; flex-direction:column; gap:6px; }
    .form-group label { font-size:13px; font-weight:600; color:#374151; }
    .form-group input, .form-group select, .form-group textarea { padding:10px 14px; border:2px solid #E5E7EB; border-radius:8px; font-size:14px; transition:all 0.2s; }
    .form-group input:focus, .form-group select:focus { outline:none; border-color:#246BCE; box-shadow:0 0 0 3px rgba(36,107,206,0.1); }
    .form-section-title { font-size:15px; font-weight:700; color:#1E3A5F; margin:16px 0 8px; padding-bottom:8px; border-bottom:2px solid #E5E7EB; grid-column:1/-1; }

    /* Modal */
    .modal-overlay { display:none; position:fixed; inset:0; background:rgba(0,0,0,0.5); backdrop-filter:blur(4px); z-index:1000; align-items:center; justify-content:center; }
    .modal-overlay.active { display:flex; }
    .modal-box { background:#fff; border-radius:20px; padding:28px; width:90%; max-width:700px; max-height:90vh; overflow-y:auto; box-shadow:0 20px 60px rgba(0,0,0,0.2); animation:slideUp 0.3s ease; }
    .modal-box.modal-lg { max-width:900px; }
    @keyframes slideUp { from{opacity:0;transform:translateY(20px)} to{opacity:1;transform:translateY(0)} }
    .modal-header { display:flex; justify-content:space-between; align-items:center; margin-bottom:20px; padding-bottom:16px; border-bottom:2px solid #E5E7EB; }
    .modal-title { font-size:20px; font-weight:700; color:#1E3A5F; }
    .modal-close { background:none; border:none; font-size:24px; color:#9CA3AF; cursor:pointer; transition:all 0.2s; width:36px; height:36px; border-radius:50%; display:flex; align-items:center; justify-content:center; }
    .modal-close:hover { background:#FEE2E2; color:#EF4444; transform:rotate(90deg); }

    /* Pagination */
    .pagination { display:flex; gap:6px; justify-content:center; align-items:center; margin-top:20px; }
    .page-btn { padding:6px 12px; border:1px solid #E5E7EB; background:#fff; border-radius:6px; cursor:pointer; font-size:13px; transition:all 0.2s; }
    .page-btn:hover { background:#F3F4F6; border-color:#246BCE; }
    .page-btn.active { background:#246BCE; color:#fff; border-color:#246BCE; }
    .page-btn:disabled { opacity:0.4; cursor:not-allowed; }

    /* Autocomplete */
    .autocomplete-wrapper { position:relative; }
    .autocomplete-input { width:100%; padding:10px 14px; border:2px solid #E5E7EB; border-radius:8px; font-size:14px; }
    .autocomplete-input:focus { outline:none; border-color:#246BCE; }
    .autocomplete-dropdown { position:absolute; top:100%; left:0; right:0; background:#fff; border:1px solid #E5E7EB; border-radius:8px; box-shadow:0 8px 24px rgba(0,0,0,0.12); z-index:100; max-height:300px; overflow-y:auto; display:none; }
    .autocomplete-item { padding:12px 16px; cursor:pointer; border-bottom:1px solid #F1F5F9; transition:background 0.15s; }
    .autocomplete-item:hover, .autocomplete-item.selected { background:#EFF6FF; }
    .autocomplete-item .name { font-weight:600; color:#1E3A5F; font-size:14px; }
    .autocomplete-item .detail { font-size:12px; color:#64748B; margin-top:2px; }
    .autocomplete-selected-info { background:#EFF6FF; border:1px solid #BFDBFE; border-radius:8px; padding:12px 16px; margin-top:8px; display:none; }
    .autocomplete-selected-info .info-name { font-weight:700; color:#1E3A5F; }
    .autocomplete-selected-info .info-detail { font-size:12px; color:#64748B; margin-top:4px; }

    /* Detail modal */
    .detail-grid { display:grid; grid-template-columns:repeat(2,1fr); gap:12px; }
    @media(max-width:600px){ .detail-grid{ grid-template-columns:1fr; } }
    .detail-item label { font-size:11px; font-weight:600; color:#9CA3AF; text-transform:uppercase; letter-spacing:0.5px; display:block; margin-bottom:2px; }
    .detail-item span { font-size:14px; color:#1E3A5F; font-weight:500; }
    .detail-section { margin-bottom:20px; }
    .detail-section-title { font-size:14px; font-weight:700; color:#246BCE; margin-bottom:12px; padding-bottom:8px; border-bottom:2px solid #DBEAFE; display:flex; align-items:center; gap:8px; }

    /* Badge Status Gizi */
    .badge-gizi-baik { background:#D1FAE5; color:#065F46; }
    .badge-stunting { background:#FEE2E2; color:#991B1B; }
    .badge-risk-stunting { background:#FED7AA; color:#9A3412; }
    .badge-gizi-kurang { background:#FECACA; color:#7F1D1D; }
    .badge-risk-gizi-kurang { background:#FEF3C7; color:#78350F; }
    .badge-risk-gizi-lebih { background:#FEF3C7; color:#92400E; }
    .badge-gizi-lebih { background:#E9D5FF; color:#6B21A8; }
    .badge-obesitas { background:#DDD6FE; color:#5B21B6; }

    /* Notification */
    #toast { position:fixed; top:20px; right:20px; z-index:9999; display:flex; flex-direction:column; gap:8px; }
    .toast-item { padding:14px 20px; border-radius:10px; color:#fff; font-size:14px; font-weight:600; box-shadow:0 4px 16px rgba(0,0,0,0.15); animation:slideInRight 0.3s ease; display:flex; align-items:center; gap:10px; min-width:280px; }
    @keyframes slideInRight { from{opacity:0;transform:translateX(100%)} to{opacity:1;transform:translateX(0)} }
    .toast-success { background:#10B981; }
    .toast-error   { background:#EF4444; }
    .toast-warning { background:#F59E0B; }

    /* Loading */
    .loading-row td { text-align:center; padding:40px; color:#9CA3AF; }
    .empty-row td { text-align:center; padding:40px; color:#9CA3AF; }

    /* Table nav arrows */
    .table-nav-wrapper { display:flex; align-items:center; gap:8px; }
    .table-nav-arrow { flex-shrink:0; width:36px; height:36px; border-radius:50%; background:linear-gradient(135deg,#4A90E2,#357ABD); border:none; box-shadow:0 2px 8px rgba(74,144,226,0.3); display:flex; align-items:center; justify-content:center; cursor:pointer; transition:all 0.3s ease; color:white; font-size:14px; }
    #scrollLeft { opacity:0.3; pointer-events:none; }
    #scrollRight { opacity:1; pointer-events:auto; }
    .table-nav-arrow.visible { opacity:1 !important; pointer-events:auto !important; }
    .table-nav-arrow.faded { opacity:0.3 !important; pointer-events:none !important; }
    .table-nav-arrow:hover { background:linear-gradient(135deg,#357ABD,#2868A8); transform:scale(1.1); }
    .table-slider-container { flex:1; overflow-x:auto; overflow-y:visible; scroll-behavior:smooth; scrollbar-width:thin; scrollbar-color:#CBD5E1 #F1F5F9; padding-bottom:8px; }
    .table-slider-container::-webkit-scrollbar { height:8px; }
    .table-slider-container::-webkit-scrollbar-track { background:#F1F5F9; border-radius:999px; }
    .table-slider-container::-webkit-scrollbar-thumb { background:#CBD5E1; border-radius:999px; }

    /* Data table */
    .data-table { width:max-content; border-collapse:separate; border-spacing:0; font-size:14px; }
    .data-table thead th { background:#F6F8FB; color:#4A5E7D; font-size:13px; font-weight:600; text-transform:uppercase; letter-spacing:0.02em; padding:14px 16px; text-align:left; border-bottom:2px solid #E7ECF3; white-space:nowrap; }
    .data-table tbody td { padding:12px 16px; vertical-align:middle; border-bottom:1px solid #E7ECF3; white-space:nowrap; font-size:14px; }
    .data-table tbody tr:nth-child(odd) { background:#FCFDFE; }
    .data-table tbody tr:nth-child(even) { background:#fff; }
    .data-table tbody tr:hover { background:#F1F5FF; }

    /* Pagination */
    .pagination-container { display:flex; justify-content:center; align-items:center; gap:12px; margin-top:20px; padding:16px; background:linear-gradient(135deg,#f0f9ff,#e0f2fe); border-radius:16px; border:1px solid #bae6fd; }
    .pagination-btn { display:flex; align-items:center; gap:8px; padding:10px 22px; border:2px solid #3b82f6; border-radius:12px; background:white; color:#3b82f6; font-size:14px; font-weight:600; cursor:pointer; transition:all 0.3s ease; min-width:130px; justify-content:center; }
    .pagination-btn:hover:not(:disabled) { background:#3b82f6; color:white; transform:translateY(-2px); box-shadow:0 4px 12px rgba(59,130,246,0.3); }
    .pagination-btn:disabled { opacity:0.4; cursor:not-allowed; border-color:#cbd5e1; color:#94a3b8; }
    .pagination-info { display:flex; flex-direction:column; align-items:center; padding:8px 20px; background:white; border-radius:12px; border:1px solid #e2e8f0; min-width:160px; }
    .pagination-info .page-number { font-size:18px; font-weight:700; color:#1e40af; }
    .pagination-info .page-text { font-size:12px; color:#64748b; margin-top:2px; }
    .pagination-dots { display:flex; gap:6px; margin-top:8px; }
    .pagination-dot { width:10px; height:10px; border-radius:50%; background:#cbd5e1; cursor:pointer; transition:all 0.3s ease; }
    .pagination-dot.active { background:#3b82f6; transform:scale(1.2); }
    .pagination-dot:hover:not(.active) { background:#93c5fd; }

    /* Action buttons */
    .action-group { display:flex; gap:6px; justify-content:center; }
    .action-btn { width:36px; height:36px; border-radius:6px; display:flex; align-items:center; justify-content:center; border:none; cursor:pointer; transition:all 0.2s ease; font-size:15px; }
    .action-btn.-chart { background:linear-gradient(135deg,#10B981,#059669); color:#fff; box-shadow:0 2px 8px rgba(16,185,129,0.3); }
    .action-btn.-chart:hover { background:linear-gradient(135deg,#059669,#047857); transform:translateY(-2px); }
    .action-btn.-view { background:#E8F1FF; color:#2563EB; }
    .action-btn.-edit { background:#FFF7E6; color:#D97706; }
    .action-btn.-delete { background:#FEECEF; color:#DC2626; }
    .action-btn:hover { transform:translateY(-1px); box-shadow:0 2px 8px rgba(0,0,0,0.1); }
</style>
<?php $__env->stopSection(); ?>

<?php $__env->startSection('content'); ?>
<div id="toast"></div>

<div class="page-header" style="margin-bottom:20px;">
    <h1 class="page-title">Data Anak</h1>
    <p class="page-subtitle"><i class="fas fa-shield-alt" style="color:#246BCE; margin-right:6px;"></i> Halaman Admin - Kelola data anak dan registrasi orang tua</p>
</div>


<div class="tab-nav">
    <button class="tab-btn active" onclick="switchTab('tabel')"><i class="fas fa-table"></i> Tabel Data Anak</button>
    <button class="tab-btn" onclick="switchTab('registrasi')"><i class="fas fa-user-plus"></i> Registrasi Data Anak (Lengkap)</button>
    <button class="tab-btn" onclick="switchTab('tambah')"><i class="fas fa-plus-circle"></i> Tambah Data Anak (Orang Tua Existing)</button>
</div>


<div id="tab-tabel" class="tab-content active">
    <div class="card">
        <div class="search-bar">
            <div class="search-wrapper" style="flex:1;">
                <i class="fas fa-search search-icon"></i>
                <input type="text" id="searchInput" class="search-input" style="width:100%;" placeholder="Cari nama anak, NIK, atau nama orang tua..." oninput="debounceSearch()">
            </div>
        </div>
        <div class="table-nav-wrapper">
            <button class="table-nav-arrow" id="scrollLeft" title="Geser kiri">
                <i class="fas fa-chevron-left"></i>
            </button>
            <div class="table-slider-container" id="tableSlider">
                <div class="table-wrapper">
                    <table id="anakTable" class="data-table">
                        <thead>
                            <tr>
                                <th>ID</th>
                                <th>NAMA ANAK</th>
                                <th>NIK ANAK</th>
                                <th>JK</th>
                                <th>TANGGAL LAHIR</th>
                                <th>TEMPAT LAHIR</th>
                                <th>USIA</th>
                                <th>BB (KG)</th>
                                <th>TB (CM)</th>
                                <th>LK (CM)</th>
                                <th>STATUS GIZI</th>
                                <th>ALAMAT</th>
                                <th>NAMA IBU</th>
                                <th>NIK IBU</th>
                                <th>AKSI</th>
                            </tr>
                        </thead>
                        <tbody id="anakTableBody">
                            <tr class="loading-row"><td colspan="15"><i class="fas fa-spinner fa-spin"></i> Memuat data...</td></tr>
                        </tbody>
                    </table>
                </div>
            </div>
            <button class="table-nav-arrow visible" id="scrollRight" title="Geser kanan">
                <i class="fas fa-chevron-right"></i>
            </button>
        </div>
        <div class="pagination-container" id="paginationContainer" style="display:none;">
            <button class="pagination-btn" id="btnPrev" onclick="goPage(currentPage-1)" disabled>
                <i class="fas fa-chevron-left"></i> Sebelumnya
            </button>
            <div class="pagination-info">
                <div class="page-number" id="pageInfo">Halaman 1 dari 1</div>
                <div class="page-text" id="pageTotal">0 total data</div>
                <div class="pagination-dots" id="paginationDots"></div>
            </div>
            <button class="pagination-btn" id="btnNext" onclick="goPage(currentPage+1)">
                Berikutnya <i class="fas fa-chevron-right"></i>
            </button>
        </div>
    </div>
</div>


<div id="tab-registrasi" class="tab-content">
    <div class="card">
        <h3 style="font-size:18px;font-weight:700;color:#1E3A5F;margin-bottom:20px;"><i class="fas fa-user-plus" style="color:#246BCE;"></i> Registrasi Data Anak Lengkap dengan Data Orang Tua</h3>
        <form id="formRegistrasi" onsubmit="submitRegistrasi(event)">
            <div class="form-grid">
                <div class="form-section-title"><i class="fas fa-home"></i> Data Orang Tua & Keluarga</div>
                <div class="form-group">
                    <label>Nama Kepala Keluarga <span style="color:red">*</span></label>
                    <input type="text" name="nama_kk" placeholder="Nama KK" required oninvalid="this.setCustomValidity('Nama kepala keluarga wajib diisi')" oninput="this.setCustomValidity(''); this.value=this.value.replace(/[^a-zA-Z\s']/g,'')">
                </div>
                <div class="form-group">
                    <label>Nama Ibu <span style="color:red">*</span></label>
                    <input type="text" name="nama_ibu" placeholder="Nama lengkap ibu" required oninvalid="this.setCustomValidity('Nama ibu wajib diisi')" oninput="this.setCustomValidity(''); this.value=this.value.replace(/[^a-zA-Z\s']/g,'')">
                </div>
                <div class="form-group">
                    <label>NIK Ibu <span style="color:red">*</span></label>
                    <input type="text" name="nik_ibu" placeholder="16 digit NIK" maxlength="16" required oninvalid="this.setCustomValidity('NIK ibu wajib diisi')" oninput="this.setCustomValidity(''); this.value=this.value.replace(/[^0-9]/g,'')">
                    <small style="color:#64748B;font-size:12px;">16 digit angka sesuai KTP</small>
                </div>
                <div class="form-group">
                    <label>Nama Ayah <span style="color:red">*</span></label>
                    <input type="text" name="nama_ayah" placeholder="Nama lengkap ayah" required oninvalid="this.setCustomValidity('Nama ayah wajib diisi')" oninput="this.setCustomValidity(''); this.value=this.value.replace(/[^a-zA-Z\s']/g,'')">
                </div>
                <div class="form-group">
                    <label>NIK Ayah <span style="color:red">*</span></label>
                    <input type="text" name="nik_ayah" placeholder="16 digit NIK" maxlength="16" required oninvalid="this.setCustomValidity('NIK ayah wajib diisi')" oninput="this.setCustomValidity(''); this.value=this.value.replace(/[^0-9]/g,'')">
                    <small style="color:#64748B;font-size:12px;">16 digit angka sesuai KTP</small>
                </div>
                <div class="form-group">
                    <label>No HP Kontak <span style="color:red">*</span></label>
                    <input type="text" name="no_hp_ibu" placeholder="+62 atau 08..." required maxlength="14" oninvalid="this.setCustomValidity('No HP kontak wajib diisi')" oninput="this.setCustomValidity(''); this.value=this.value.replace(/[^0-9+]/g,'')">
                    <small style="color:#64748B;font-size:12px;">Format: +62XXXXXXXXXX atau 08XXXXXXXXX (maks 13 angka)</small>
                </div>
                <div class="form-group">
                    <label>RT <span style="color:red">*</span></label>
                    <input type="text" name="rt" placeholder="001" maxlength="3" required oninvalid="this.setCustomValidity('RT wajib diisi')" oninput="this.setCustomValidity('')">
                    <small style="color:#64748B;font-size:12px;">Contoh: 001 atau 12</small>
                </div>
                <div class="form-group">
                    <label>RW <span style="color:red">*</span></label>
                    <input type="text" name="rw" placeholder="005" maxlength="3" required oninvalid="this.setCustomValidity('RW wajib diisi')" oninput="this.setCustomValidity('')">
                    <small style="color:#64748B;font-size:12px;">Contoh: 005 atau 8</small>
                </div>
                <div class="form-group" style="grid-column:1/-1">
                    <label>Alamat Lengkap <span style="color:red">*</span></label>
                    <textarea name="alamat" placeholder="Jalan, Kelurahan, Kecamatan, Kota" rows="2" class="form-group input" style="padding:10px 14px;border:2px solid #E5E7EB;border-radius:8px;font-size:14px;resize:vertical;" required oninvalid="this.setCustomValidity('Alamat lengkap wajib diisi')" oninput="this.setCustomValidity('')"></textarea>
                </div>

                <div class="form-section-title"><i class="fas fa-baby"></i> Data Anak</div>
                <div class="form-group">
                    <label>Nama Anak <span style="color:red">*</span></label>
                    <input type="text" name="nama_anak" placeholder="Nama lengkap anak" required oninvalid="this.setCustomValidity('Nama anak wajib diisi')" oninput="this.setCustomValidity(''); this.value=this.value.replace(/[^a-zA-Z\s']/g,'')">
                </div>
                <div class="form-group">
                    <label>NIK Anak <span style="color:red">*</span></label>
                    <input type="text" name="nik_anak" placeholder="16 digit NIK" maxlength="16" required oninvalid="this.setCustomValidity('NIK anak wajib diisi')" oninput="this.setCustomValidity(''); this.value=this.value.replace(/[^0-9]/g,'')">
                    <small style="color:#64748B;font-size:12px;">16 digit angka sesuai KTP</small>
                </div>
                <div class="form-group">
                    <label>Jenis Kelamin <span style="color:red">*</span></label>
                    <select name="jenis_kelamin" required oninvalid="this.setCustomValidity('Jenis kelamin wajib dipilih')" oninput="this.setCustomValidity('')">
                        <option value="">-- Pilih --</option>
                        <option value="L">Laki-laki</option>
                        <option value="P">Perempuan</option>
                    </select>
                </div>
                <div class="form-group">
                    <label>Tanggal Lahir <span style="color:red">*</span></label>
                    <input type="date" name="tanggal_lahir" max="<?php echo e(date('Y-m-d')); ?>" required oninvalid="this.setCustomValidity('Tanggal lahir wajib diisi')" oninput="this.setCustomValidity('')">
                </div>
                <div class="form-group">
                    <label>Tempat Lahir <span style="color:red">*</span></label>
                    <input type="text" name="tempat_lahir" placeholder="Kota/kabupaten lahir" required oninvalid="this.setCustomValidity('Tempat lahir wajib diisi')" oninput="this.setCustomValidity('')">
                </div>

                <div class="form-section-title"><i class="fas fa-weight"></i> Data Pengukuran (Opsional)</div>
                <div class="form-group">
                    <label>Berat Badan (kg)</label>
                    <input type="number" name="berat_badan" placeholder="Contoh: 7.5" step="0.1" min="1.5" max="30" oninvalid="this.setCustomValidity('Berat badan harus antara 1.5 - 30 kg')" oninput="this.setCustomValidity('')">
                </div>
                <div class="form-group">
                    <label>Tinggi Badan (cm)</label>
                    <input type="number" name="tinggi_badan" placeholder="Contoh: 65" step="0.1" min="40" max="130" oninvalid="this.setCustomValidity('Tinggi badan harus antara 40 - 130 cm')" oninput="this.setCustomValidity('')">
                </div>
                <div class="form-group">
                    <label>Lingkar Kepala (cm)</label>
                    <input type="number" name="lingkar_kepala" placeholder="Contoh: 42" step="0.1" min="20" max="60" oninvalid="this.setCustomValidity('Lingkar kepala harus antara 20 - 60 cm')" oninput="this.setCustomValidity('')">
                </div>
                <div class="form-group">
                    <label>Cara Ukur</label>
                    <select name="cara_ukur">
                        <option value="">-- Pilih --</option>
                        <option value="berbaring">Berbaring (< 2 tahun)</option>
                        <option value="berdiri">Berdiri (≥ 2 tahun)</option>
                    </select>
                </div>
            </div>
            <div style="margin-top:24px;display:flex;gap:12px;justify-content:flex-end;">
                <button type="reset" class="btn btn-outline"><i class="fas fa-undo"></i> Reset Form</button>
                <button type="submit" class="btn btn-primary" id="btnRegistrasi"><i class="fas fa-save"></i> Simpan Registrasi</button>
            </div>
        </form>
    </div>
</div>


<div id="tab-tambah" class="tab-content">
    <div class="card">
        <h3 style="font-size:18px;font-weight:700;color:#1E3A5F;margin-bottom:8px;"><i class="fas fa-plus-circle" style="color:#246BCE;"></i> Tambah Data Anak (Anak ke-2, ke-3, dst)</h3>
        <p style="font-size:13px;color:#64748B;margin-bottom:20px;">Gunakan fitur ini untuk menambah anak berikutnya dari orang tua yang sudah terdaftar.</p>
        <form id="formTambah" onsubmit="submitTambah(event)">
            <div class="form-grid">
                <div class="form-section-title"><i class="fas fa-search"></i> Cari Orang Tua</div>
                <div class="form-group" style="grid-column:1/-1">
                    <label>Cari Nama Ibu <span style="color:red">*</span></label>
                    <div class="autocomplete-wrapper">
                        <input type="text" id="parentSearch" class="autocomplete-input" placeholder="Ketik nama ibu (min 2 karakter)..." autocomplete="off">
                        <div class="autocomplete-dropdown" id="parentDropdown"></div>
                    </div>
                    <input type="hidden" id="selectedParentId" name="parent_id">
                    <div class="autocomplete-selected-info" id="parentSelectedInfo">
                        <div class="info-name" id="parentSelectedName"></div>
                        <div class="info-detail" id="parentSelectedDetail"></div>
                    </div>
                </div>

                <div class="form-section-title"><i class="fas fa-baby"></i> Data Anak Baru</div>
                <div class="form-group">
                    <label>Nama Anak <span style="color:red">*</span></label>
                    <input type="text" name="nama_anak" placeholder="Nama lengkap anak" required oninvalid="this.setCustomValidity('Nama anak wajib diisi')" oninput="this.setCustomValidity(''); this.value=this.value.replace(/[^a-zA-Z\s']/g,'')">
                </div>
                <div class="form-group">
                    <label>NIK Anak <span style="color:red">*</span></label>
                    <input type="text" name="nik_anak" placeholder="16 digit NIK" maxlength="16" required oninvalid="this.setCustomValidity('NIK anak wajib diisi')" oninput="this.setCustomValidity(''); this.value=this.value.replace(/[^0-9]/g,'')">
                    <small style="color:#64748B;font-size:12px;">16 digit angka sesuai KTP</small>
                </div>
                <div class="form-group">
                    <label>Jenis Kelamin <span style="color:red">*</span></label>
                    <select name="jenis_kelamin" required oninvalid="this.setCustomValidity('Jenis kelamin wajib dipilih')" oninput="this.setCustomValidity('')">
                        <option value="">-- Pilih --</option>
                        <option value="L">Laki-laki</option>
                        <option value="P">Perempuan</option>
                    </select>
                </div>
                <div class="form-group">
                    <label>Tanggal Lahir <span style="color:red">*</span></label>
                    <input type="date" name="tanggal_lahir" max="<?php echo e(date('Y-m-d')); ?>" required oninvalid="this.setCustomValidity('Tanggal lahir wajib diisi')" oninput="this.setCustomValidity('')">
                </div>
                <div class="form-group">
                    <label>Tempat Lahir <span style="color:red">*</span></label>
                    <input type="text" name="tempat_lahir" placeholder="Kota/kabupaten lahir" required oninvalid="this.setCustomValidity('Tempat lahir wajib diisi')" oninput="this.setCustomValidity('')">
                </div>
                <div class="form-group">
                    <label>Anak Ke- <span style="color:red">*</span></label>
                    <input type="number" name="anak_ke" id="anakKeInput" value="2" min="1" max="20" readonly style="background:#f9fafb;">
                    <small style="color:#64748B;font-size:12px;"><i class="fas fa-info-circle"></i> Otomatis terisi setelah memilih orang tua</small>
                </div>

                <div class="form-section-title"><i class="fas fa-weight"></i> Data Pengukuran</div>
                <div class="form-group">
                    <label>Berat Badan (kg)</label>
                    <input type="number" name="berat_badan" placeholder="0.0" step="0.1" min="1.5" max="30">
                    <small style="color:#64748B;font-size:12px;">Masukkan berat badan dalam kg (contoh: 12.5)</small>
                </div>
                <div class="form-group">
                    <label>Tinggi Badan (cm)</label>
                    <input type="number" name="tinggi_badan" placeholder="0" step="0.1" min="40" max="130">
                    <small style="color:#64748B;font-size:12px;">Masukkan tinggi badan dalam cm (contoh: 83.5)</small>
                </div>
                <div class="form-group">
                    <label>Lingkar Kepala (cm)</label>
                    <input type="number" name="lingkar_kepala" placeholder="0.0" step="0.1" min="20" max="60">
                    <small style="color:#64748B;font-size:12px;">Masukkan lingkar kepala dalam cm (contoh: 43.2)</small>
                </div>
                <div class="form-group">
                    <label>Cara Ukur</label>
                    <select name="cara_ukur">
                        <option value="">-- Pilih Cara Ukur --</option>
                        <option value="berbaring">Berbaring (< 2 tahun)</option>
                        <option value="berdiri">Berdiri (≥ 2 tahun)</option>
                    </select>
                    <small style="color:#64748B;font-size:12px;">Pilih metode pengukuran tinggi badan</small>
                </div>
            </div>
            <div style="margin-top:24px;display:flex;gap:12px;justify-content:flex-end;">
                <button type="reset" class="btn btn-outline" onclick="clearParentSelection()"><i class="fas fa-undo"></i> Reset Form</button>
                <button type="submit" class="btn btn-primary" id="btnTambah"><i class="fas fa-save"></i> Simpan Data Anak</button>
            </div>
        </form>
    </div>
</div>


<div class="modal-overlay" id="modalDetail">
    <div class="modal-box modal-lg">
        <div class="modal-header">
            <h3 class="modal-title"><i class="fas fa-user-circle" style="color:#246BCE;"></i> Detail Data Anak</h3>
            <button class="modal-close" onclick="closeModal('modalDetail')">&times;</button>
        </div>
        <div id="detailContent">Memuat...</div>
        <div style="margin-top:20px;display:flex;gap:10px;justify-content:flex-end;">
            <button class="btn btn-warning" id="btnEditFromDetail" onclick="openEditFromDetail()"><i class="fas fa-edit"></i> Edit</button>
            <button class="btn btn-outline" onclick="closeModal('modalDetail')">Tutup</button>
        </div>
    </div>
</div>


<div class="modal-overlay" id="modalEdit">
    <div class="modal-box">
        <div class="modal-header">
            <h3 class="modal-title"><i class="fas fa-edit" style="color:#F59E0B;"></i> Edit Data Anak</h3>
            <button class="modal-close" onclick="closeModal('modalEdit')">&times;</button>
        </div>
        <form id="formEdit" onsubmit="submitEdit(event)">
            <input type="hidden" id="editId">
            <div class="form-grid">
                <div class="form-section-title"><i class="fas fa-baby"></i> Data Anak</div>
                <div class="form-group">
                    <label>Nama Anak <span style="color:red">*</span></label>
                    <input type="text" id="editNamaAnak" name="nama_anak" required>
                </div>
                <div class="form-group">
                    <label>NIK Anak <span style="color:red">*</span></label>
                    <input type="text" id="editNikAnak" name="nik_anak" maxlength="16" placeholder="16 digit NIK" required>
                    <small style="color:#64748B;font-size:12px;">16 digit angka sesuai KTP</small>
                </div>
                <div class="form-group">
                    <label>Jenis Kelamin <span style="color:red">*</span></label>
                    <select id="editJenisKelamin" name="jenis_kelamin" required>
                        <option value="L">Laki-laki</option>
                        <option value="P">Perempuan</option>
                    </select>
                </div>
                <div class="form-group">
                    <label>Tanggal Lahir <span style="color:red">*</span></label>
                    <input type="date" id="editTanggalLahir" name="tanggal_lahir" max="<?php echo e(date('Y-m-d')); ?>" required>
                </div>
                <div class="form-group">
                    <label>Tempat Lahir <span style="color:red">*</span></label>
                    <input type="text" id="editTempatLahir" name="tempat_lahir" required>
                </div>
                <div class="form-group">
                    <label>Anak Ke-</label>
                    <input type="number" id="editAnakKe" name="anak_ke" min="1" max="20">
                </div>

                <div class="form-section-title"><i class="fas fa-home"></i> Data Orang Tua & Keluarga</div>
                <div class="form-group">
                    <label>Nama Kepala Keluarga</label>
                    <input type="text" id="editNamaKK" name="nama_kk">
                </div>
                <div class="form-group">
                    <label>Nama Ibu <span style="color:red">*</span></label>
                    <input type="text" id="editNamaIbu" name="nama_ibu" required>
                </div>
                <div class="form-group">
                    <label>NIK Ibu <span style="color:red">*</span></label>
                    <input type="text" id="editNikIbu" name="nik_ibu" maxlength="16" placeholder="16 digit NIK" required>
                    <small style="color:#64748B;font-size:12px;">16 digit angka sesuai KTP</small>
                </div>
                <div class="form-group">
                    <label>Nama Ayah <span style="color:red">*</span></label>
                    <input type="text" id="editNamaAyah" name="nama_ayah" required>
                </div>
                <div class="form-group">
                    <label>NIK Ayah <span style="color:red">*</span></label>
                    <input type="text" id="editNikAyah" name="nik_ayah" maxlength="16" placeholder="16 digit NIK" required>
                    <small style="color:#64748B;font-size:12px;">16 digit angka sesuai KTP</small>
                </div>
                <div class="form-group">
                    <label>No HP Kontak <span style="color:red">*</span></label>
                    <input type="text" id="editHp" name="hp_kontak_ortu" placeholder="+62 atau 08..." maxlength="14" required>
                    <small style="color:#64748B;font-size:12px;">Format: +62XXXXXXXXXX atau 08XXXXXXXXX (maks 13 angka)</small>
                </div>
                <div class="form-group">
                    <label>RT</label>
                    <input type="text" id="editRt" name="rt" maxlength="3">
                </div>
                <div class="form-group">
                    <label>RW</label>
                    <input type="text" id="editRw" name="rw" maxlength="3">
                </div>
                <div class="form-group" style="grid-column:1/-1">
                    <label>Alamat Lengkap</label>
                    <textarea id="editAlamat" name="alamat" rows="2" style="padding:10px 14px;border:2px solid #E5E7EB;border-radius:8px;font-size:14px;resize:vertical;"></textarea>
                </div>
            </div>
            <div style="margin-top:20px;display:flex;gap:10px;justify-content:flex-end;">
                <button type="submit" class="btn btn-warning" id="btnSaveEdit"><i class="fas fa-save"></i> Simpan Perubahan</button>
                <button type="button" class="btn btn-outline" onclick="closeModal('modalEdit')">Batal</button>
            </div>
        </form>
    </div>
</div>


<div class="modal-overlay" id="modalHapus">
    <div class="modal-box" style="max-width:420px;">
        <div class="modal-header">
            <h3 class="modal-title" style="color:#EF4444;"><i class="fas fa-trash"></i> Hapus Data Anak</h3>
            <button class="modal-close" onclick="closeModal('modalHapus')">&times;</button>
        </div>
        <p style="color:#374151;margin-bottom:20px;">Apakah Anda yakin ingin menghapus data anak <strong id="hapusNama"></strong>? Data akan dihapus permanen beserta riwayat pengukuran dan imunisasinya.</p>
        <div style="display:flex;gap:10px;justify-content:flex-end;">
            <button class="btn btn-danger" id="btnKonfirmasiHapus"><i class="fas fa-trash"></i> Ya, Hapus</button>
            <button class="btn btn-outline" onclick="closeModal('modalHapus')">Batal</button>
        </div>
    </div>
</div>


<div class="modal-overlay" id="modalHapusPengukuran" style="z-index:1100;">
    <div class="modal-box" style="max-width:420px;">
        <div class="modal-header">
            <h3 class="modal-title" style="color:#EF4444;"><i class="fas fa-trash"></i> Hapus Pengukuran</h3>
            <button class="modal-close" onclick="closeModal('modalHapusPengukuran')">&times;</button>
        </div>
        <input type="hidden" id="hapusPengukuranId">
        <input type="hidden" id="hapusPengukuranAnakId">
        <p style="color:#374151;margin-bottom:20px;">Apakah Anda yakin ingin menghapus data pengukuran ini? Data akan dihapus permanen.</p>
        <div style="display:flex;gap:10px;justify-content:flex-end;">
            <button class="btn btn-danger" id="btnKonfirmasiHapusPengukuran" onclick="doHapusPengukuran()"><i class="fas fa-trash"></i> Ya, Hapus</button>
            <button class="btn btn-outline" onclick="closeModal('modalHapusPengukuran')">Batal</button>
        </div>
    </div>
</div>
<?php $__env->stopSection(); ?>

<?php $__env->startSection('scripts'); ?>
<script>
// ============================================================
// STATE
// ============================================================
let allAnak = [], currentPage = 1, perPage = 10, searchTimer = null, currentDetailId = null, hapusId = null;

// ============================================================
// TOAST NOTIFICATION
// ============================================================
function toast(msg, type = 'success') {
    const icons = { success:'check-circle', error:'times-circle', warning:'exclamation-triangle' };
    const el = document.createElement('div');
    el.className = `toast-item toast-${type}`;
    el.innerHTML = `<i class="fas fa-${icons[type]||'info-circle'}"></i> ${msg}`;
    document.getElementById('toast').appendChild(el);
    setTimeout(() => el.remove(), 4000);
}

// ============================================================
// TABS
// ============================================================
function switchTab(tab) {
    document.querySelectorAll('.tab-btn').forEach((b,i) => b.classList.toggle('active', ['tabel','registrasi','tambah'][i] === tab));
    document.querySelectorAll('.tab-content').forEach(c => c.classList.remove('active'));
    document.getElementById('tab-' + tab).classList.add('active');
}

// ============================================================
// LOAD DATA ANAK
// ============================================================
async function loadAnak() {
    const search = document.getElementById('searchInput').value.trim();
    const tbody  = document.getElementById('anakTableBody');
    tbody.innerHTML = '<tr class="loading-row"><td colspan="15"><i class="fas fa-spinner fa-spin"></i> Memuat data...</td></tr>';

    try {
        const url = `<?php echo e(route('anak.list')); ?>?q=${encodeURIComponent(search)}&limit=200`;
        const res = await fetch(url, { headers: { 'X-CSRF-TOKEN': CSRF_TOKEN, 'Accept': 'application/json' }, credentials: 'same-origin' });
        const data = await res.json();

        if (!data.success) { toast(data.message || 'Gagal memuat data', 'error'); return; }

        allAnak = data.data;
        const tc = document.getElementById('totalCount');
        if (tc) tc.textContent = allAnak.length;
        currentPage = 1;
        renderTable();
    } catch (e) {
        tbody.innerHTML = '<tr class="empty-row"><td colspan="15"><i class="fas fa-exclamation-triangle"></i> Gagal memuat data</td></tr>';
    }
}

function renderTable() {
    const tbody = document.getElementById('anakTableBody');
    const start = (currentPage - 1) * perPage;
    const page  = allAnak.slice(start, start + perPage);

    if (!page.length) {
        tbody.innerHTML = '<tr class="empty-row"><td colspan="15"><i class="fas fa-inbox"></i> Tidak ada data</td></tr>';
        document.getElementById('paginationContainer').style.display = 'none';
        return;
    }

    const statusBadge = (s, anakId, namaAnak) => {
        const map = {
            'Gizi Baik':            'badge-gizi-baik',
            'Stunting':             'badge-stunting',
            'Risiko Stunting':      'badge-risk-stunting',
            'Gizi Kurang':          'badge-gizi-kurang',
            'Beresiko Gizi Kurang': 'badge-risk-gizi-kurang',
            'Beresiko Gizi Lebih':  'badge-risk-gizi-lebih',
            'Gizi Lebih':           'badge-gizi-lebih',
            'Obesitas':             'badge-obesitas',
        };
        const cls = map[s] || 'badge-secondary';
        if (!s) return `<span class="badge badge-secondary">-</span>`;
        return `<span class="badge ${cls}" style="cursor:pointer;" onclick="openRiwayatGizi(${anakId}, '${(namaAnak||'').replace(/'/g,"\\'")}')">
            ${s} <i class="fas fa-history" style="font-size:10px;margin-left:3px;opacity:0.7;"></i>
        </span>`;
    };

    const jkBadge = (jk) => {
        if (jk === 'L') return `<span class="badge badge-info" style="font-size:11px;padding:3px 8px;">L</span>`;
        if (jk === 'P') return `<span class="badge badge-warning" style="font-size:11px;padding:3px 8px;">P</span>`;
        return '-';
    };

    tbody.innerHTML = page.map((a) => `
        <tr id="row-${a.id}">
            <td>${a.id}</td>
            <td class="nama-anak-cell"><strong>${a.nama_anak}</strong></td>
            <td><code style="font-size:12px;">${a.nik_anak || '-'}</code></td>
            <td>${jkBadge(a.jenis_kelamin)}</td>
            <td>${a.tanggal_lahir ? new Date(a.tanggal_lahir.substring(0,10)+'T00:00:00').toLocaleDateString('id-ID') : '-'}</td>
            <td>${a.tempat_lahir || '-'}</td>
            <td>${a.usia || '-'}</td>
            <td>${a.berat_badan ? parseFloat(a.berat_badan).toFixed(2) : '-'}</td>
            <td>${a.tinggi_badan ? parseFloat(a.tinggi_badan).toFixed(2) : '-'}</td>
            <td>${a.lingkar_kepala ? parseFloat(a.lingkar_kepala).toFixed(2) : '-'}</td>
            <td>${statusBadge(a.status_gizi, a.id, a.nama_anak)}</td>
            <td>${a.alamat_domisili || '-'}</td>
            <td>${a.nama_ibu || '-'}</td>
            <td><code style="font-size:12px;">${a.nik_ibu || '-'}</code></td>
            <td>
                <div class="action-group">
                    <a href="/grafik-pertumbuhan/${a.id}" class="action-btn -chart" title="Grafik Pertumbuhan"><i class="fas fa-chart-line"></i></a>
                    <button class="action-btn -view" onclick="openDetail(${a.id})" title="Lihat Detail"><i class="fas fa-eye"></i></button>
                    <button class="action-btn -edit" onclick="openEdit(${a.id})" title="Edit"><i class="fas fa-edit"></i></button>
                    <button class="action-btn -delete" onclick="confirmHapus(${a.id}, '${a.nama_anak.replace(/'/g,"\\'")}')"><i class="fas fa-trash"></i></button>
                </div>
            </td>
        </tr>
    `).join('');

    renderPagination();
    updateScrollArrows();
}

function renderPagination() {
    const total = Math.ceil(allAnak.length / perPage);
    const container = document.getElementById('paginationContainer');

    if (total <= 1) { container.style.display = 'none'; return; }
    container.style.display = 'flex';

    document.getElementById('btnPrev').disabled = currentPage === 1;
    document.getElementById('btnNext').disabled = currentPage === total;
    document.getElementById('pageInfo').textContent = `Halaman ${currentPage} dari ${total}`;
    document.getElementById('pageTotal').textContent = `${allAnak.length} total data`;

    // Render dots
    let dots = '';
    for (let i = 1; i <= total; i++) {
        dots += `<div class="pagination-dot ${i===currentPage?'active':''}" onclick="goPage(${i})" title="Halaman ${i}"></div>`;
    }
    document.getElementById('paginationDots').innerHTML = dots;
}

function goPage(p) {
    const total = Math.ceil(allAnak.length / perPage);
    if (p < 1 || p > total) return;
    currentPage = p;
    renderTable();
}

function scrollTable(amount) {
    const slider = document.querySelector('.table-wrapper');
    if (slider) slider.scrollLeft += amount;
    setTimeout(updateScrollArrows, 100);
}

function updateScrollArrows() {
    const slider = document.querySelector('.table-wrapper');
    if (!slider) return;
    const leftBtn  = document.getElementById('scrollLeft');
    const rightBtn = document.getElementById('scrollRight');
    const atLeft   = slider.scrollLeft <= 10;
    const atRight  = slider.scrollLeft >= slider.scrollWidth - slider.clientWidth - 10;
    if (leftBtn)  { leftBtn.classList.toggle('visible', !atLeft); leftBtn.classList.toggle('faded', atLeft); }
    if (rightBtn) { rightBtn.classList.toggle('faded', atRight); rightBtn.classList.toggle('visible', !atRight); }
}

// Pasang event listener scroll pada tabel
document.addEventListener('DOMContentLoaded', function() {
    const slider = document.querySelector('.table-wrapper');
    if (slider) {
        slider.addEventListener('scroll', updateScrollArrows);
        setTimeout(updateScrollArrows, 500);
    }
    // Pasang event listener tombol scroll
    const btnLeft  = document.getElementById('scrollLeft');
    const btnRight = document.getElementById('scrollRight');
    if (btnLeft)  btnLeft.addEventListener('click',  function() { scrollTable(-300); });
    if (btnRight) btnRight.addEventListener('click', function() { scrollTable(300); });
});

function debounceSearch() {
    clearTimeout(searchTimer);
    searchTimer = setTimeout(loadAnak, 400);
}

// ============================================================
// DETAIL
// ============================================================
async function openDetail(id) {
    currentDetailId = id;
    document.getElementById('detailContent').innerHTML = '<div style="text-align:center;padding:40px;"><i class="fas fa-spinner fa-spin fa-2x" style="color:#246BCE;"></i></div>';
    openModal('modalDetail');

    try {
        const res  = await fetch(`/web/anak/${id}`, { headers: { 'X-CSRF-TOKEN': CSRF_TOKEN, 'Accept': 'application/json' }, credentials: 'same-origin' });
        const data = await res.json();
        if (!data.success) { document.getElementById('detailContent').innerHTML = '<p style="color:red;">Gagal memuat detail.</p>'; return; }

        const d = data.data;

        // Badge status gizi
        const giziMap = {
            'Gizi Baik':            'badge-gizi-baik',
            'Stunting':             'badge-stunting',
            'Risiko Stunting':      'badge-risk-stunting',
            'Gizi Kurang':          'badge-gizi-kurang',
            'Beresiko Gizi Kurang': 'badge-risk-gizi-kurang',
            'Beresiko Gizi Lebih':  'badge-risk-gizi-lebih',
            'Gizi Lebih':           'badge-gizi-lebih',
            'Obesitas':             'badge-obesitas',
        };
        const giziBadge = (s) => s
            ? `<span class="badge ${giziMap[s]||'badge-secondary'}">${s}</span>`
            : '<span class="badge badge-secondary">Belum diukur</span>';

        // Z-score color
        const zColor = (v) => v === null || v === undefined ? '#6B7280' : (v < -2 ? '#DC2626' : (v > 1 ? '#F59E0B' : '#059669'));
        const zLabel = (v) => v === null || v === undefined ? '-' : parseFloat(v).toFixed(2);

        // IMT
        const imt = (d.berat_badan && d.tinggi_badan)
            ? (parseFloat(d.berat_badan) / Math.pow(parseFloat(d.tinggi_badan) / 100, 2)).toFixed(1)
            : null;

        // Zscore dari riwayat terakhir
        const lastR = d.riwayat_pengukuran?.[0];

        document.getElementById('detailContent').innerHTML = `
            <div class="detail-section">
                <div class="detail-section-title"><i class="fas fa-baby"></i> Data Anak</div>
                <div class="detail-grid">
                    <div class="detail-item"><label>Nama Anak</label><span>${d.nama_anak}</span></div>
                    <div class="detail-item"><label>NIK Anak</label><span>${d.nik_anak||'-'}</span></div>
                    <div class="detail-item"><label>Jenis Kelamin</label><span>${d.jenis_kelamin==='L'?'Laki-laki':'Perempuan'}</span></div>
                    <div class="detail-item"><label>Tanggal Lahir</label><span>${d.tanggal_lahir ? new Date(d.tanggal_lahir.substring(0,10)+'T00:00:00').toLocaleDateString('id-ID',{day:'numeric',month:'long',year:'numeric'}) : '-'}</span></div>
                    <div class="detail-item"><label>Tempat Lahir</label><span>${d.tempat_lahir||'-'}</span></div>
                    <div class="detail-item"><label>Usia</label><span>${d.umur_display||'-'}</span></div>
                    <div class="detail-item"><label>Anak Ke</label><span>${d.anak_ke||1}</span></div>
                    <div class="detail-item"><label>Status Gizi</label><span>${giziBadge(d.status_gizi)}</span></div>
                </div>
            </div>
            <div class="detail-section">
                <div class="detail-section-title"><i class="fas fa-home"></i> Data Orang Tua</div>
                <div class="detail-grid">
                    <div class="detail-item"><label>Nama Ibu</label><span>${d.nama_ibu||'-'}</span></div>
                    <div class="detail-item"><label>NIK Ibu</label><span>${d.nik_ibu||'-'}</span></div>
                    <div class="detail-item"><label>Nama Ayah</label><span>${d.nama_ayah||'-'}</span></div>
                    <div class="detail-item"><label>NIK Ayah</label><span>${d.nik_ayah||'-'}</span></div>
                    <div class="detail-item"><label>No HP</label><span>${d.hp_kontak_ortu||'-'}</span></div>
                    <div class="detail-item"><label>Nama KK</label><span>${d.nama_kk||'-'}</span></div>
                    <div class="detail-item" style="grid-column:1/-1"><label>Alamat</label><span>${d.alamat_domisili||'-'}${d.rt_rw?' RT/RW '+d.rt_rw:''}</span></div>
                </div>
            </div>
            ${d.berat_badan ? `
            <div class="detail-section">
                <div class="detail-section-title"><i class="fas fa-weight"></i> Pengukuran Terakhir</div>
                <div class="detail-grid">
                    <div class="detail-item"><label>Berat Badan</label><span>${parseFloat(d.berat_badan).toFixed(1)} kg</span></div>
                    <div class="detail-item"><label>Tinggi Badan</label><span>${parseFloat(d.tinggi_badan).toFixed(1)} cm</span></div>
                    ${d.lingkar_kepala ? `<div class="detail-item"><label>Lingkar Kepala</label><span>${parseFloat(d.lingkar_kepala).toFixed(1)} cm</span></div>` : ''}
                    ${imt ? `<div class="detail-item"><label>IMT</label><span>${imt} kg/m²</span></div>` : ''}
                    <div class="detail-item"><label>Cara Ukur</label><span>${d.cara_ukur ? (d.cara_ukur === 'berdiri' ? 'Berdiri' : 'Berbaring') : '-'}</span></div>
                    <div class="detail-item"><label>Tanggal Ukur</label><span>${d.tanggal_penimbangan_terakhir ? new Date(d.tanggal_penimbangan_terakhir.substring(0,10)+'T00:00:00').toLocaleDateString('id-ID',{day:'numeric',month:'long',year:'numeric'}) : '-'}</span></div>
                </div>
                ${lastR ? `
                <div style="margin-top:12px;padding:12px;background:#F8FAFC;border-radius:8px;border:1px solid #E5E7EB;">
                    <div style="font-size:12px;font-weight:700;color:#4A6FA3;margin-bottom:8px;text-transform:uppercase;letter-spacing:0.5px;">Z-Score WHO</div>
                    <div style="display:grid;grid-template-columns:repeat(3,1fr);gap:8px;font-size:13px;">
                        <div style="text-align:center;padding:8px;background:#fff;border-radius:6px;border:1px solid #E5E7EB;">
                            <div style="color:#9CA3AF;font-size:11px;margin-bottom:2px;">TB/U (HAZ)</div>
                            <strong style="color:${zColor(lastR.z_tbu)};">${zLabel(lastR.z_tbu)}</strong>
                            ${lastR.kat_tbu ? `<div style="font-size:10px;color:${zColor(lastR.z_tbu)};margin-top:2px;">${lastR.kat_tbu}</div>` : ''}
                        </div>
                        <div style="text-align:center;padding:8px;background:#fff;border-radius:6px;border:1px solid #E5E7EB;">
                            <div style="color:#9CA3AF;font-size:11px;margin-bottom:2px;">BB/U (WAZ)</div>
                            <strong style="color:${zColor(lastR.z_bbu)};">${zLabel(lastR.z_bbu)}</strong>
                            ${lastR.kat_bbu ? `<div style="font-size:10px;color:${zColor(lastR.z_bbu)};margin-top:2px;">${lastR.kat_bbu}</div>` : ''}
                        </div>
                        <div style="text-align:center;padding:8px;background:#fff;border-radius:6px;border:1px solid #E5E7EB;">
                            <div style="color:#9CA3AF;font-size:11px;margin-bottom:2px;">BB/TB (WHZ)</div>
                            <strong style="color:${zColor(lastR.z_bbtb)};">${zLabel(lastR.z_bbtb)}</strong>
                            ${lastR.kat_bbtb ? `<div style="font-size:10px;color:${zColor(lastR.z_bbtb)};margin-top:2px;">${lastR.kat_bbtb}</div>` : ''}
                        </div>
                    </div>
                    <div style="margin-top:6px;font-size:11px;color:#9CA3AF;text-align:center;">
                        <span style="color:#059669;">■</span> Normal &nbsp;
                        <span style="color:#F59E0B;">■</span> Berisiko (>+1) &nbsp;
                        <span style="color:#DC2626;">■</span> Masalah (<-2)
                    </div>
                </div>` : ''}
            </div>` : ''}
            <div class="detail-section">
                <div class="detail-section-title"><i class="fas fa-syringe"></i> Imunisasi (${d.imunisasi_count} kali)</div>
                ${d.riwayat_imunisasi?.length ? `<div style="display:flex;flex-wrap:wrap;gap:8px;">${d.riwayat_imunisasi.map(i=>`<span class="badge badge-success">${i.nama_vaksin} (${i.tanggal ? new Date(i.tanggal.substring(0,10)+'T00:00:00').toLocaleDateString('id-ID',{day:'numeric',month:'short',year:'numeric'}) : '-'})</span>`).join('')}</div>` : '<p style="color:#9CA3AF;font-size:13px;">Belum ada riwayat imunisasi</p>'}
            </div>
        `;
    } catch (e) {
        document.getElementById('detailContent').innerHTML = '<p style="color:red;">Gagal memuat detail.</p>';
    }
}

function openEditFromDetail() {
    closeModal('modalDetail');
    if (currentDetailId) openEdit(currentDetailId);
}

// ============================================================
// EDIT
// ============================================================
async function openEdit(id) {
    const anak = allAnak.find(a => a.id === id);
    if (!anak) { toast('Data tidak ditemukan', 'error'); return; }

    // Ambil nama_kk dari detail API karena tidak ada di list
    let namaKK = anak.nama_kk || '';
    if (!namaKK) {
        try {
            const res = await fetch(`/web/anak/${id}`, { headers: { 'X-CSRF-TOKEN': CSRF_TOKEN, 'Accept': 'application/json' }, credentials: 'same-origin' });
            const data = await res.json();
            if (data.success) namaKK = data.data.nama_kk || '';
        } catch (_) {}
    }

    // Parse RT/RW from combined rt_rw field (format: "001/005" or "1/5")
    let rt = '', rw = '';
    if (anak.rt_rw) {
        const parts = anak.rt_rw.split('/');
        rt = parts[0] || '';
        rw = parts[1] || '';
    }

    document.getElementById('editId').value          = anak.id;
    document.getElementById('editNamaAnak').value    = anak.nama_anak || '';
    document.getElementById('editNikAnak').value     = anak.nik_anak || '';
    document.getElementById('editJenisKelamin').value= anak.jenis_kelamin || 'L';
    document.getElementById('editTanggalLahir').value= anak.tanggal_lahir || '';
    document.getElementById('editTempatLahir').value = anak.tempat_lahir || '';
    document.getElementById('editAnakKe').value      = anak.anak_ke || 1;
    document.getElementById('editNamaKK').value      = namaKK;
    document.getElementById('editNamaIbu').value     = anak.nama_ibu || '';
    document.getElementById('editNikIbu').value      = anak.nik_ibu || '';
    document.getElementById('editNamaAyah').value    = anak.nama_ayah || '';
    document.getElementById('editNikAyah').value     = anak.nik_ayah || '';
    document.getElementById('editHp').value          = anak.hp_kontak_ortu || '';
    document.getElementById('editRt').value          = rt;
    document.getElementById('editRw').value          = rw;
    document.getElementById('editAlamat').value      = anak.alamat_domisili || '';

    openModal('modalEdit');
}

async function submitEdit(e) {
    e.preventDefault();
    const id  = document.getElementById('editId').value;
    const btn = document.getElementById('btnSaveEdit');
    const form = document.getElementById('formEdit');
    const formData = new FormData(form);
    const payload  = {};
    
    // Collect form data
    formData.forEach((v, k) => { if (v) payload[k] = v; });

    // --- VALIDASI ---
    const namaAnak  = (payload.nama_anak       || '').trim();
    const namaIbu   = (payload.nama_ibu        || '').trim();
    const namaAyah  = (payload.nama_ayah       || '').trim();
    const namaKK    = (payload.nama_kk         || '').trim();
    const nikAnak   = (payload.nik_anak        || '').trim();
    const nikIbu    = (payload.nik_ibu         || '').trim();
    const nikAyah   = (payload.nik_ayah        || '').trim();
    const hp        = (payload.hp_kontak_ortu  || '').trim();
    const alamat    = (payload.alamat          || '').trim();

    const errNamaAnak  = validateNama(namaAnak,  'Nama Anak');
    const errNamaIbu   = validateNama(namaIbu,   'Nama Ibu');
    const errNamaAyah  = validateNama(namaAyah,  'Nama Ayah');
    const errNamaKK    = namaKK ? validateNama(namaKK, 'Nama Kepala Keluarga') : null;
    const errNikAnak   = validateNIK(nikAnak,  'NIK Anak');
    const errNikIbu    = validateNIK(nikIbu,   'NIK Ibu');
    const errNikAyah   = validateNIK(nikAyah,  'NIK Ayah');
    const errHP        = validateHP(hp);
    const errAlamat    = validateAlamat(alamat);

    const errors = [errNamaAnak, errNamaIbu, errNamaAyah, errNamaKK, errNikAnak, errNikIbu, errNikAyah, errHP, errAlamat].filter(Boolean);
    if (errors.length) { toast(errors[0], 'error'); return; }

    // Auto-capitalize sebelum kirim
    payload.nama_anak  = toTitleCase(namaAnak);
    payload.nama_ibu   = toTitleCase(namaIbu);
    payload.nama_ayah  = toTitleCase(namaAyah);
    if (namaKK) payload.nama_kk = toTitleCase(namaKK);
    if (payload.tempat_lahir) payload.tempat_lahir = toTitleCase(payload.tempat_lahir.trim());

    // Combine RT and RW into rt_rw field (format: "001/005")
    if (payload.rt || payload.rw) {
        payload.rt_rw = `${payload.rt || ''}/${payload.rw || ''}`;
        delete payload.rt;
        delete payload.rw;
    }
    
    // Rename alamat to alamat_domisili to match backend
    if (payload.alamat) {
        payload.alamat_domisili = payload.alamat;
        delete payload.alamat;
    }

    btn.disabled = true; btn.innerHTML = '<i class="fas fa-spinner fa-spin"></i> Menyimpan...';

    try {
        const res  = await fetch(`/web/anak/${id}`, {
            method: 'PUT',
            headers: { 'Content-Type': 'application/json', 'X-CSRF-TOKEN': CSRF_TOKEN, 'Accept': 'application/json' },
            credentials: 'same-origin',
            body: JSON.stringify(payload),
        });
        const data = await res.json();

        if (data.success) {
            toast('Data berhasil diperbarui!', 'success');
            closeModal('modalEdit');
            loadAnak();
        } else {
            toast(data.message || 'Gagal menyimpan', 'error');
        }
    } catch (err) {
        toast('Koneksi gagal', 'error');
    } finally {
        btn.disabled = false; btn.innerHTML = '<i class="fas fa-save"></i> Simpan Perubahan';
    }
}

// ============================================================
// HAPUS
// ============================================================
function confirmHapus(id, nama) {
    hapusId = id;
    document.getElementById('hapusNama').textContent = nama;
    document.getElementById('btnKonfirmasiHapus').onclick = () => doHapus(id);
    openModal('modalHapus');
}

async function doHapus(id) {
    const btn = document.getElementById('btnKonfirmasiHapus');
    btn.disabled = true; btn.innerHTML = '<i class="fas fa-spinner fa-spin"></i> Menghapus...';

    try {
        const res  = await fetch(`/web/anak/${id}`, {
            method: 'DELETE',
            headers: { 'X-CSRF-TOKEN': CSRF_TOKEN, 'Accept': 'application/json' },
            credentials: 'same-origin',
        });
        const data = await res.json();

        if (data.success) {
            toast(data.message, 'success');
            closeModal('modalHapus');
            loadAnak();
        } else {
            toast(data.message || 'Gagal menghapus', 'error');
        }
    } catch (err) {
        toast('Koneksi gagal', 'error');
    } finally {
        btn.disabled = false; btn.innerHTML = '<i class="fas fa-trash"></i> Ya, Hapus';
    }
}

// ============================================================
// HELPER VALIDASI
// ============================================================

// Kapitalisasi setiap kata (huruf pertama kapital, sisanya kecil)
function toTitleCase(str) {
    return str.replace(/\w\S*/g, txt => txt.charAt(0).toUpperCase() + txt.substr(1).toLowerCase());
}

// Validasi NIK: 16 digit angka
function validateNIK(nik, label) {
    if (!nik) return `${label} wajib diisi.`;
    if (!/^\d{16}$/.test(nik)) return `${label} harus 16 digit angka.`;
    return null;
}

// Validasi No HP: +62 atau 08, maksimal 13 angka total
function validateHP(hp) {
    if (!hp) return 'No HP wajib diisi.';
    if (/^\+62/.test(hp)) {
        // +62 diikuti 8-11 digit → total karakter +62XXXXXXXXXXX = maks 14 karakter tapi angkanya maks 13
        const digits = hp.replace(/^\+62/, '');
        if (!/^\d{8,11}$/.test(digits)) return 'Format +62: diikuti 8–11 digit angka (maks 13 angka total).';
    } else if (/^08/.test(hp)) {
        if (!/^08\d{7,11}$/.test(hp)) return 'Format 08: diikuti 7–11 digit angka (maks 13 angka total).';
    } else {
        return 'No HP harus diawali +62 atau 08.';
    }
    return null;
}

// Validasi nama: hanya huruf, spasi, apostrof — dan harus diawali huruf kapital tiap kata
function validateNama(nama, label) {
    if (!nama) return `${label} wajib diisi.`;
    if (!/^[a-zA-Z\s'.]+$/.test(nama)) return `${label} hanya boleh berisi huruf, spasi, atau tanda baca nama.`;
    const words = nama.trim().split(/\s+/);
    for (const w of words) {
        if (w && w[0] !== w[0].toUpperCase()) return `${label}: setiap kata harus diawali huruf kapital.`;
    }
    return null;
}

// Validasi alamat: boleh huruf, angka, spasi, dan simbol umum
function validateAlamat(alamat) {
    if (!alamat) return null; // alamat opsional
    if (alamat.trim().length < 5) return 'Alamat terlalu pendek (minimal 5 karakter).';
    return null;
}

// Auto-capitalize input nama saat blur
function autoCapitalize(inputEl) {
    inputEl.addEventListener('blur', function() {
        if (this.value) this.value = toTitleCase(this.value);
    });
}

// ============================================================
// REGISTRASI LENGKAP
// ============================================================
async function submitRegistrasi(e) {
    e.preventDefault();
    const btn  = document.getElementById('btnRegistrasi');
    const form = document.getElementById('formRegistrasi');
    const fd   = new FormData(form);
    const payload = {};
    fd.forEach((v, k) => { if (v) payload[k] = v; });

    // --- VALIDASI ---
    const namaKK    = (payload.nama_kk    || '').trim();
    const namaIbu   = (payload.nama_ibu   || '').trim();
    const namaAyah  = (payload.nama_ayah  || '').trim();
    const namaAnak  = (payload.nama_anak  || '').trim();
    const nikIbu    = (payload.nik_ibu    || '').trim();
    const nikAyah   = (payload.nik_ayah   || '').trim();
    const nikAnak   = (payload.nik_anak   || '').trim();
    const hp        = (payload.no_hp_ibu  || '').trim();
    const alamat    = (payload.alamat     || '').trim();

    const errNamaKK   = validateNama(namaKK,   'Nama Kepala Keluarga');
    const errNamaIbu  = validateNama(namaIbu,  'Nama Ibu');
    const errNamaAyah = validateNama(namaAyah, 'Nama Ayah');
    const errNamaAnak = validateNama(namaAnak, 'Nama Anak');
    const errNikIbu   = validateNIK(nikIbu,   'NIK Ibu');
    const errNikAyah  = validateNIK(nikAyah,  'NIK Ayah');
    const errNikAnak  = validateNIK(nikAnak,  'NIK Anak');
    const errHP       = validateHP(hp);
    const errAlamat   = validateAlamat(alamat);

    const errors = [errNamaKK, errNamaIbu, errNamaAyah, errNamaAnak, errNikIbu, errNikAyah, errNikAnak, errHP, errAlamat].filter(Boolean);
    if (errors.length) { toast(errors[0], 'error'); return; }

    // Auto-capitalize sebelum kirim
    payload.nama_kk   = toTitleCase(namaKK);
    payload.nama_ibu  = toTitleCase(namaIbu);
    payload.nama_ayah = toTitleCase(namaAyah);
    payload.nama_anak = toTitleCase(namaAnak);
    if (payload.tempat_lahir) payload.tempat_lahir = toTitleCase(payload.tempat_lahir.trim());

    // Gabungkan RT dan RW menjadi rt_rw (format: "001/005")
    if (payload.rt || payload.rw) {
        payload.rt_rw = `${payload.rt || ''}/${payload.rw || ''}`;
        delete payload.rt;
        delete payload.rw;
    }

    btn.disabled = true; btn.innerHTML = '<i class="fas fa-spinner fa-spin"></i> Menyimpan...';

    try {
        const res  = await fetch('<?php echo e(route("anak.store")); ?>', {
            method: 'POST',
            headers: { 'Content-Type': 'application/json', 'X-CSRF-TOKEN': CSRF_TOKEN, 'Accept': 'application/json' },
            credentials: 'same-origin',
            body: JSON.stringify(payload),
        });
        const data = await res.json();

        if (data.success) {
            toast(data.message, 'success');
            form.reset();
            switchTab('tabel');
            loadAnak();
        } else {
            toast(data.message || 'Gagal menyimpan', 'error');
        }
    } catch (err) {
        toast('Koneksi gagal', 'error');
    } finally {
        btn.disabled = false; btn.innerHTML = '<i class="fas fa-save"></i> Simpan Registrasi';
    }
}

// ============================================================
// TAMBAH ANAK BARU + AUTOCOMPLETE
// ============================================================
let parentSearchTimer = null;

document.getElementById('parentSearch').addEventListener('input', function() {
    clearTimeout(parentSearchTimer);
    const q = this.value.trim();
    if (q.length < 2) { document.getElementById('parentDropdown').style.display = 'none'; return; }
    parentSearchTimer = setTimeout(() => searchParents(q), 300);
});

async function searchParents(q) {
    try {
        const res  = await fetch('<?php echo e(route("anak.parents")); ?>', {
            method: 'POST',
            headers: { 'Content-Type': 'application/json', 'X-CSRF-TOKEN': CSRF_TOKEN, 'Accept': 'application/json' },
            credentials: 'same-origin',
            body: JSON.stringify({ search: q }),
        });
        const data = await res.json();
        const dd   = document.getElementById('parentDropdown');

        if (!data.success || !data.data.length) {
            dd.innerHTML = '<div class="autocomplete-item"><div class="detail">Tidak ada hasil</div></div>';
            dd.style.display = 'block';
            return;
        }

        dd.innerHTML = data.data.map((p, idx) => {
            // Simpan data di window object agar aman dari karakter khusus
            window._parentData = window._parentData || {};
            window._parentData[idx] = p;
            return `
            <div class="autocomplete-item" onclick="selectParent(${idx})">
                <div class="name">${p.nama_ibu}</div>
                <div class="detail">NIK: ${p.nik_ibu} | ${p.jumlah_anak} anak | ${p.alamat||'-'}</div>
            </div>`;
        }).join('');
        dd.style.display = 'block';
    } catch (e) {}
}

function selectParent(idx) {
    const p = (window._parentData || {})[idx];
    if (!p) return;
    document.getElementById('selectedParentId').value = p.id || '';
    document.getElementById('parentSearch').value     = p.nama_ibu;
    document.getElementById('parentDropdown').style.display = 'none';

    const info = document.getElementById('parentSelectedInfo');
    document.getElementById('parentSelectedName').textContent   = `✅ ${p.nama_ibu} (NIK: ${p.nik_ibu})`;
    document.getElementById('parentSelectedDetail').textContent = `Sudah punya ${p.jumlah_anak} anak | ${p.alamat||'-'}`;
    info.style.display = 'block';
}

function clearParentSelection() {
    document.getElementById('selectedParentId').value = '';
    document.getElementById('parentSearch').value     = '';
    document.getElementById('parentSelectedInfo').style.display = 'none';
    document.getElementById('parentDropdown').style.display     = 'none';
}

document.addEventListener('click', function(e) {
    if (!e.target.closest('.autocomplete-wrapper')) {
        document.getElementById('parentDropdown').style.display = 'none';
    }
});

async function submitTambah(e) {
    e.preventDefault();
    const parentId = document.getElementById('selectedParentId').value;
    if (!parentId) { toast('Pilih orang tua terlebih dahulu!', 'warning'); return; }

    const btn  = document.getElementById('btnTambah');
    const form = document.getElementById('formTambah');
    const fd   = new FormData(form);
    const payload = { parent_id: parseInt(parentId) };
    fd.forEach((v, k) => { if (v && k !== 'parent_id') payload[k] = v; });

    // --- VALIDASI ---
    const namaAnak = (payload.nama_anak || '').trim();
    const nikAnak  = (payload.nik_anak  || '').trim();

    const errNamaAnak = validateNama(namaAnak, 'Nama Anak');
    const errNikAnak  = validateNIK(nikAnak,   'NIK Anak');

    const errors = [errNamaAnak, errNikAnak].filter(Boolean);
    if (errors.length) { toast(errors[0], 'error'); return; }

    // Auto-capitalize sebelum kirim
    payload.nama_anak = toTitleCase(namaAnak);
    if (payload.tempat_lahir) payload.tempat_lahir = toTitleCase(payload.tempat_lahir.trim());

    btn.disabled = true; btn.innerHTML = '<i class="fas fa-spinner fa-spin"></i> Menyimpan...';

    try {
        const res  = await fetch('<?php echo e(route("anak.storeTambah")); ?>', {
            method: 'POST',
            headers: { 'Content-Type': 'application/json', 'X-CSRF-TOKEN': CSRF_TOKEN, 'Accept': 'application/json' },
            credentials: 'same-origin',
            body: JSON.stringify(payload),
        });
        const data = await res.json();

        if (data.success) {
            toast(data.message, 'success');
            form.reset();
            clearParentSelection();
            switchTab('tabel');
            loadAnak();
        } else {
            toast(data.message || 'Gagal menyimpan', 'error');
        }
    } catch (err) {
        toast('Koneksi gagal', 'error');
    } finally {
        btn.disabled = false; btn.innerHTML = '<i class="fas fa-save"></i> Tambah Anak';
    }
}

// ============================================================
// MODAL HELPERS
// ============================================================
function openModal(id)  { document.getElementById(id).classList.add('active'); }
function closeModal(id) { document.getElementById(id).classList.remove('active'); }

document.querySelectorAll('.modal-overlay').forEach(m => {
    m.addEventListener('click', function(e) {
        if (e.target === this) this.classList.remove('active');
    });
});

// ============================================================
// RIWAYAT STATUS GIZI + TAMBAH PENGUKURAN
// ============================================================
async function openRiwayatGizi(anakId, namaAnak) {
    document.getElementById('riwayatGiziNama').textContent = namaAnak;
    document.getElementById('pengukuranAnakId').value = anakId;
    document.getElementById('formTambahPengukuran').reset();
    document.getElementById('pengukuranAnakId').value = anakId;
    document.getElementById('riwayatGiziBody').innerHTML = '<tr><td colspan="11" style="text-align:center;padding:20px;"><i class="fas fa-spinner fa-spin"></i> Memuat...</td></tr>';
    const footer = document.getElementById('riwayatGiziFooter');
    if (footer) footer.style.display = 'none';
    openModal('modalRiwayatGizi');
    await loadRiwayatGizi(anakId);
}

async function loadRiwayatGizi(anakId) {
    try {
        const res = await fetch(`/web/pengukuran/${anakId}/riwayat`, {
            headers: { 'X-CSRF-TOKEN': CSRF_TOKEN, 'Accept': 'application/json' },
            credentials: 'same-origin'
        });
        const data = await res.json();
        if (!data.success || !data.data || !data.data.length) {
            document.getElementById('riwayatGiziBody').innerHTML = '<tr><td colspan="11" style="text-align:center;padding:3rem;color:#6B7280;">Belum ada riwayat pengukuran</td></tr>';
            return;
        }
        const statusMap = { 'Gizi Baik':'badge-gizi-baik','Stunting':'badge-stunting','Risiko Stunting':'badge-risk-stunting','Gizi Kurang':'badge-gizi-kurang','Beresiko Gizi Kurang':'badge-risk-gizi-kurang','Beresiko Gizi Lebih':'badge-risk-gizi-lebih','Gizi Lebih':'badge-gizi-lebih','Obesitas':'badge-obesitas' };
        const zColor = (v) => (v === null || v === undefined) ? '#6B7280' : (v < -2 ? '#DC2626' : (v > 1 ? '#F59E0B' : '#059669'));
        document.getElementById('riwayatGiziBody').innerHTML = data.data.map((r, i) => {
            const tgl = r.tanggal_ukur ? new Date(r.tanggal_ukur + 'T00:00:00').toLocaleDateString('id-ID', {day:'numeric',month:'short',year:'numeric'}) : '-';
            const cls = statusMap[r.overall_8] || 'badge-secondary';
            const no = data.data.length - i;
            return `<tr style="border-bottom:1px solid #E5E7EB;">
                <td style="text-align:center;font-weight:600;color:#6B7280;">${no}</td>
                <td style="font-weight:600;">${tgl}</td>
                <td style="text-align:center;">${r.umur_bulan ? parseFloat(r.umur_bulan).toFixed(1) + ' bln' : '-'}</td>
                <td style="text-align:center;font-weight:600;color:#059669;">${r.bb_kg ? parseFloat(r.bb_kg).toFixed(1) : '-'}</td>
                <td style="text-align:center;font-weight:600;color:#0369A1;">${r.tb_pb_cm ? parseFloat(r.tb_pb_cm).toFixed(1) : '-'}</td>
                <td style="text-align:center;">${r.lk_cm ? parseFloat(r.lk_cm).toFixed(1) : '-'}</td>
                <td style="text-align:center;">${r.imt ? parseFloat(r.imt).toFixed(2) : '-'}</td>
                <td style="text-align:center;font-weight:600;color:${zColor(r.z_tbu)};">${(r.z_tbu !== null && r.z_tbu !== undefined) ? parseFloat(r.z_tbu).toFixed(2) : '-'}</td>
                <td style="text-align:center;font-weight:600;color:${zColor(r.z_bbu)};">${(r.z_bbu !== null && r.z_bbu !== undefined) ? parseFloat(r.z_bbu).toFixed(2) : '-'}</td>
                <td style="text-align:center;font-weight:600;color:${zColor(r.z_bbtb)};">${(r.z_bbtb !== null && r.z_bbtb !== undefined) ? parseFloat(r.z_bbtb).toFixed(2) : '-'}</td>
                <td style="text-align:center;"><span class="badge ${cls}" style="font-size:11px;padding:4px 8px;">${r.overall_8 || 'Belum diukur'}</span><br><span onclick="hapusPengukuran(${r.id}, ${anakId})" style="margin-top:4px;display:inline-block;cursor:pointer;font-size:11px;color:#DC2626;" title="Hapus pengukuran ini"><i class="fas fa-trash"></i> Hapus</span></td>
            </tr>`;
        }).join('');
        const lastDate = data.data[0]?.tanggal_ukur ? new Date(data.data[0].tanggal_ukur + 'T00:00:00').toLocaleDateString('id-ID', {day:'numeric',month:'short',year:'numeric'}) : '-';
        const footer = document.getElementById('riwayatGiziFooter');
        if (footer) {
            footer.innerHTML = `<div style="display:flex;align-items:center;gap:16px;font-size:14px;"><div style="flex:1;"><strong style="color:#0369A1;">Total Pengukuran:</strong><span style="color:#075985;font-size:18px;font-weight:700;"> ${data.data.length} kali</span></div><div style="flex:1;text-align:right;"><strong style="color:#065F46;">Terakhir:</strong><span style="color:#047857;font-size:16px;font-weight:600;"> ${lastDate}</span></div></div>`;
            footer.style.display = 'block';
        }
    } catch (e) {
        document.getElementById('riwayatGiziBody').innerHTML = '<tr><td colspan="11" style="text-align:center;padding:20px;color:#EF4444;"><i class="fas fa-times-circle"></i> Gagal memuat riwayat</td></tr>';
    }
}

async function submitPengukuranBaru(e) {
    e.preventDefault();
    const anakId = document.getElementById('pengukuranAnakId').value;
    const btn = document.getElementById('btnSimpanPengukuran');
    const payload = {
        anak_id:      anakId,
        tanggal_ukur: document.getElementById('pengukuranTanggal').value,
        bb_kg:        document.getElementById('pengukuranBB').value,
        tb_cm:        document.getElementById('pengukuranTB').value,
        lk_cm:        document.getElementById('pengukuranLK').value || null,
        cara_ukur:    document.getElementById('pengukuranCaraUkur').value,
    };
    btn.disabled = true;
    btn.innerHTML = '<i class="fas fa-spinner fa-spin"></i> Menyimpan...';
    try {
        const res = await fetch('/web/pengukuran', {
            method: 'POST',
            headers: { 'Content-Type': 'application/json', 'X-CSRF-TOKEN': CSRF_TOKEN, 'Accept': 'application/json' },
            credentials: 'same-origin',
            body: JSON.stringify(payload)
        });
        const data = await res.json();
        if (data.success) {
            toast(`Pengukuran berhasil! Status gizi: ${data.status_gizi}`, 'success');
            document.getElementById('formTambahPengukuran').reset();
            document.getElementById('pengukuranAnakId').value = anakId;
            await loadRiwayatGizi(anakId);
            loadAnak();
        } else {
            toast(data.message || 'Gagal menyimpan', 'error');
        }
    } catch (err) {
        toast('Koneksi gagal', 'error');
    } finally {
        btn.disabled = false;
        btn.innerHTML = '<i class="fas fa-save"></i> Simpan Pengukuran';
    }
}

async function hapusPengukuran(id, anakId) {
    // Tampilkan modal konfirmasi
    document.getElementById('hapusPengukuranId').value = id;
    document.getElementById('hapusPengukuranAnakId').value = anakId;
    openModal('modalHapusPengukuran');
}

async function doHapusPengukuran() {
    const id = document.getElementById('hapusPengukuranId').value;
    const anakId = document.getElementById('hapusPengukuranAnakId').value;
    const btn = document.getElementById('btnKonfirmasiHapusPengukuran');
    btn.disabled = true; btn.innerHTML = '<i class="fas fa-spinner fa-spin"></i> Menghapus...';
    try {
        const res = await fetch(`/web/pengukuran/${id}`, {
            method: 'DELETE',
            headers: { 'X-CSRF-TOKEN': CSRF_TOKEN, 'Accept': 'application/json' },
            credentials: 'same-origin'
        });
        const data = await res.json();
        if (data.success) {
            toast('Pengukuran berhasil dihapus', 'success');
            closeModal('modalHapusPengukuran');
            await loadRiwayatGizi(anakId);
            loadAnak();
        } else {
            toast(data.message || 'Gagal menghapus', 'error');
        }
    } catch (err) {
        toast('Koneksi gagal', 'error');
    } finally {
        btn.disabled = false; btn.innerHTML = '<i class="fas fa-trash"></i> Ya, Hapus';
    }
}

// ============================================================
// INIT
// ============================================================
document.addEventListener('DOMContentLoaded', function() {
    loadAnak();
    const params = new URLSearchParams(window.location.search);
    const tab = params.get('tab');
    if (tab === 'tambah' || tab === 'registrasi') switchTab(tab);

    // Auto-capitalize pada semua input nama di form registrasi & tambah
    const namaFields = [
        'nama_kk', 'nama_ibu', 'nama_ayah', 'nama_anak', 'tempat_lahir'
    ];
    document.querySelectorAll('input[type="text"]').forEach(input => {
        if (namaFields.includes(input.name)) autoCapitalize(input);
    });

    // Auto-capitalize pada field edit modal
    ['editNamaAnak','editNamaIbu','editNamaAyah','editNamaKK','editTempatLahir'].forEach(id => {
        const el = document.getElementById(id);
        if (el) autoCapitalize(el);
    });

    // Auto-format No HP: otomatis tambah +62 saat fokus jika kosong
    document.querySelectorAll('input[name="no_hp_ibu"], #editHp').forEach(input => {
        input.addEventListener('focus', function() {
            if (!this.value) this.value = '+62';
        });
        input.addEventListener('input', function() {
            // Batasi panjang: +62 + 11 digit = 14 karakter, atau 08 + 11 digit = 13 karakter
            if (this.value.startsWith('+62') && this.value.length > 14) {
                this.value = this.value.slice(0, 14);
            } else if (this.value.startsWith('08') && this.value.length > 13) {
                this.value = this.value.slice(0, 13);
            }
        });
    });
});
</script>


<div class="modal-overlay" id="modalRiwayatGizi">
    <div class="modal-box" style="max-width:1100px;">
        <div class="modal-header">
            <h3 class="modal-title"><i class="fas fa-history" style="color:#246BCE;"></i> Riwayat Pengukuran &mdash; <span id="riwayatGiziNama"></span></h3>
            <button class="modal-close" onclick="closeModal('modalRiwayatGizi')">&times;</button>
        </div>
        <div style="background:#F0F9FF;border:2px solid #BFDBFE;border-radius:12px;padding:16px;margin-bottom:20px;">
            <h4 style="font-size:14px;font-weight:700;color:#1E40AF;margin-bottom:12px;"><i class="fas fa-plus-circle"></i> Tambah Pengukuran Baru</h4>
            <form id="formTambahPengukuran" onsubmit="submitPengukuranBaru(event)">
                <input type="hidden" id="pengukuranAnakId">
                <div style="display:grid;grid-template-columns:repeat(auto-fit,minmax(140px,1fr));gap:10px;">
                    <div class="form-group"><label style="font-size:12px;">Tanggal Ukur *</label><input type="date" id="pengukuranTanggal" name="tanggal_ukur" max="<?php echo e(date('Y-m-d')); ?>" value="<?php echo e(date('Y-m-d')); ?>" required style="padding:8px 10px;border:2px solid #E5E7EB;border-radius:8px;font-size:13px;"></div>
                    <div class="form-group"><label style="font-size:12px;">Berat Badan (kg) *</label><input type="number" id="pengukuranBB" name="bb_kg" placeholder="12.5" step="0.1" min="1.5" max="30" required style="padding:8px 10px;border:2px solid #E5E7EB;border-radius:8px;font-size:13px;" oninvalid="this.setCustomValidity('Berat badan harus antara 1.5 - 30 kg')" oninput="this.setCustomValidity('')"></div>
                    <div class="form-group"><label style="font-size:12px;">Tinggi Badan (cm) *</label><input type="number" id="pengukuranTB" name="tb_cm" placeholder="85" step="0.1" min="40" max="130" required style="padding:8px 10px;border:2px solid #E5E7EB;border-radius:8px;font-size:13px;" oninvalid="this.setCustomValidity('Tinggi badan harus antara 40 - 130 cm')" oninput="this.setCustomValidity('')"></div>
                    <div class="form-group"><label style="font-size:12px;">Lingkar Kepala (cm)</label><input type="number" id="pengukuranLK" name="lk_cm" placeholder="48" step="0.1" min="20" max="60" style="padding:8px 10px;border:2px solid #E5E7EB;border-radius:8px;font-size:13px;" oninvalid="this.setCustomValidity('Lingkar kepala harus antara 20 - 60 cm')" oninput="this.setCustomValidity('')"></div>
                    <div class="form-group"><label style="font-size:12px;">Cara Ukur *</label><select id="pengukuranCaraUkur" name="cara_ukur" required style="padding:8px 10px;border:2px solid #E5E7EB;border-radius:8px;font-size:13px;"><option value="berbaring">Berbaring (&lt;2 th)</option><option value="berdiri">Berdiri (&ge;2 th)</option></select></div>
                </div>
                <div style="margin-top:10px;display:flex;gap:8px;justify-content:flex-end;"><button type="submit" class="btn btn-primary" id="btnSimpanPengukuran" style="font-size:13px;padding:7px 14px;"><i class="fas fa-save"></i> Simpan Pengukuran</button></div>
            </form>
        </div>
        <p style="font-size:13px;color:#64748B;margin-bottom:10px;"><i class="fas fa-list"></i> Riwayat pengukuran (terbaru di atas)</p>
        <div style="overflow-x:auto;">
            <table style="width:100%;border-collapse:collapse;font-size:13px;">
                <thead>
                    <tr style="background:#F3F4F6;">
                        <th style="padding:12px;text-align:center;">No</th>
                        <th style="padding:12px;">Tanggal Ukur</th>
                        <th style="padding:12px;text-align:center;">Usia (bln)</th>
                        <th style="padding:12px;text-align:center;">BB (kg)</th>
                        <th style="padding:12px;text-align:center;">TB/PB (cm)</th>
                        <th style="padding:12px;text-align:center;">LK (cm)</th>
                        <th style="padding:12px;text-align:center;">IMT</th>
                        <th style="padding:12px;text-align:center;">Z-TB/U</th>
                        <th style="padding:12px;text-align:center;">Z-BB/U</th>
                        <th style="padding:12px;text-align:center;">Z-BB/TB</th>
                        <th style="padding:12px;text-align:center;">Status Gizi</th>
                        <th style="padding:12px;text-align:center;">Aksi</th>
                    </tr>
                </thead>
                <tbody id="riwayatGiziBody">
                    <tr><td colspan="11" style="text-align:center;padding:20px;color:#9CA3AF;">Memuat...</td></tr>
                </tbody>
            </table>
        </div>
        <div id="riwayatGiziFooter" style="display:none;margin-top:20px;padding:16px;background:linear-gradient(135deg,#F0F9FF,#E0F2FE);border-radius:12px;border:1px solid #BAE6FD;"></div>
        <div style="margin-top:16px;display:flex;justify-content:flex-end;">
            <button class="btn btn-outline" onclick="closeModal('modalRiwayatGizi')">Tutup</button>
        </div>
    </div>
</div>
<?php $__env->stopSection(); ?>


<?php echo $__env->make('layouts.app', \Illuminate\Support\Arr::except(get_defined_vars(), ['__data', '__path']))->render(); ?><?php /**PATH D:\TUGAS IZHA\SEMESTER 4\PROJECT WEB\poscare_laravel\resources\views/anak/index.blade.php ENDPATH**/ ?>