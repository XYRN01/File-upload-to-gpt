# Audit Proyek Tools Sakti Bamm

Tanggal audit: 22 Desember 2026  
Lokasi solution: `C:\Users\BAMS\source\repos\ToolsSakti\ToolsSakti.slnx`

## Ringkasan

Solution berisi empat proyek bergaya klasik (.NET Framework): pustaka Core, pustaka CorelBridge, aplikasi WPF Launcher, dan pustaka WPF UI. Keempatnya menargetkan .NET Framework 4.8. UI saat ini adalah dashboard statis dengan satu tombol uji koneksi. Kode bridge memiliki percobaan koneksi COM ke ProgID `CorelDRAW.Application.27` dan membaca nama dokumen/jumlah seleksi secara late-bound.

**Penilaian:** fondasi awal WPF dan percobaan COM sudah ada, tetapi proyek belum siap disebut Native WPF Docker CorelDRAW 2026. Belum ada mekanisme docking/embedding ke jendela CorelDRAW, siklus hidup COM yang aman, arsitektur fitur, atau verifikasi runtime terhadap instalasi CorelDRAW 2026.

## Fakta yang ditemukan

### Struktur proyek dan file sumber

```text
ToolsSakti.slnx
├── ToolsSakti.Core/                 class library, .NET Framework 4.8
│   ├── Class1.cs
│   ├── CorelBridge/
│   │   ├── Core lBridge Service.cs  (nama file mengandung spasi; kelas internal kosong)
│   │   ├── DocumentService.cs
│   │   └── SelectionService.cs
│   ├── Modules/IToolsSaktiModule.cs
│   └── Properties/AssemblyInfo.cs
├── ToolsSakti.CorelBridge/          class library, .NET Framework 4.8
│   ├── Class1.cs
│   ├── CorelApplicationService.cs
│   ├── CorelBridgeHost.cs
│   ├── CorelDocumentService.cs
│   └── Properties/AssemblyInfo.cs
├── ToolsSakti.Launcher/             WPF WinExe, .NET Framework 4.8
│   ├── App.xaml[.cs]
│   ├── MainWindow.xaml[.cs]
│   ├── App.config
│   └── Properties/{AssemblyInfo.cs, Resources.*, Settings.*}
└── ToolsSakti.UI/                   WPF class library, .NET Framework 4.8
    ├── UserControl1.xaml[.cs]
    └── Properties/{AssemblyInfo.cs, Resources.*, Settings.*}
```

Ada tiga file XAML aplikasi: `App.xaml`, `MainWindow.xaml`, dan `UserControl1.xaml`. File C# utama yang menjadi perilaku aplikasi/bridge: `App.xaml.cs`, `MainWindow.xaml.cs`, `UserControl1.xaml.cs`, `CorelApplicationService.cs`, `CorelBridgeHost.cs`, `CorelDocumentService.cs`, `DocumentService.cs`, `SelectionService.cs`, dan `IToolsSaktiModule.cs`; sisanya sebagian besar placeholder atau file metadata/designer. Solution menggunakan format `.slnx` dan mencantumkan empat proyek.

### Kondisi proyek dan dependensi

| Proyek | Target dan jenis | Referensi yang terlihat | Kondisi |
|---|---|---|---|
| ToolsSakti.Core | .NET Framework 4.8, library | Referensi framework standar; tidak ada ProjectReference | Berisi layanan seleksi/dokumen late-bound yang terpisah dari bridge aktual, interface modul, serta placeholder. |
| ToolsSakti.CorelBridge | .NET Framework 4.8, library | Referensi framework standar; tidak ada referensi Corel type library/PIA dan tidak ada ProjectReference | Implementasi koneksi COM dan pembacaan dokumen paling nyata berada di sini. |
| ToolsSakti.UI | .NET Framework 4.8, WPF library | ProjectReference ke Core dan CorelBridge; referensi WPF framework | Satu UserControl dashboard; code-behind membuat CorelBridgeHost dan menjalankan pemeriksaan sinkron. |
| ToolsSakti.Launcher | .NET Framework 4.8, WPF WinExe | ProjectReference ke UI dan CorelBridge; referensi WPF framework | StartupUri membuka MainWindow yang hanya menampilkan UserControl1. |

Tidak ditemukan `packages.config`, NuGet lock/assets/config, atau dependensi paket eksternal di solution. Ini hanya menjelaskan file yang ditemukan, bukan membuktikan tidak ada ketergantungan runtime di luar repo. UI mereferensikan CorelBridge secara langsung dan juga melalui code-behind; Launcher mereferensikan CorelBridge tetapi kode launcher yang diperiksa tidak menggunakannya. Core mempunyai implementasi layanan Corel lain yang tidak dipakai UI saat ini.

### Implementasi CorelBridge dan COM

**Fakta:** `CorelApplicationService` mencoba `Marshal.GetActiveObject("CorelDRAW.Application.27")`, kemudian jika gagal menggunakan `Type.GetTypeFromProgID` dan `Activator.CreateInstance`. Maka metode `TryGetRunningApplication` berpotensi meluncurkan/mengaktifkan CorelDRAW, bukan hanya menemukan instance yang sudah berjalan. `CorelDocumentService` memakai `dynamic` untuk `ActiveDocument`, `Name`, dan `ActiveSelectionRange.Count`. `CorelBridgeHost` menyusun status koneksi dan informasi dokumen. UI memanggil host saat tombol ditekan.

**Fakta:** tidak ditemukan referensi interop Corel, wrapper COM bertipe kuat, validasi versi aplikasi, pemantauan perubahan dokumen/seleksi, maupun pelepasan COM eksplisit (`Marshal.ReleaseComObject`/strategi ownership). Tidak ada opsi arsitektur/bitness eksplisit selain `AnyCPU` pada konfigurasi aplikasi dan library.

**Hipotesis/perlu validasi:** sufiks ProgID `.27` tampaknya dimaksudkan untuk CorelDRAW 2026, tetapi audit file ini tidak memverifikasi ProgID pada mesin target atau registry CorelDRAW yang terpasang. Kompatibilitas API anggota late-bound terhadap instalasi aktual juga belum diuji. Penggunaan COM dari thread WPF utama kemungkinan berjalan pada apartment STA standar WPF, namun belum ada desain eksplisit untuk serialisasi akses COM atau penanganan hang.

### UI dan fitur

**Fakta:** MainWindow berukuran tetap minimum dan memuat UserControl dashboard. Sidebar menampilkan kategori Jersey Tools, Auto Nesting, Alignment, PowerClip, Object Tools, dan Import/Export, namun tombol-tombol tersebut belum memiliki handler/navigasi. Konten dashboard bersifat informatif/statik. Satu-satunya tindakan fungsional yang terlihat adalah tombol test koneksi. Belum ditemukan MVVM, command, DI/container, konfigurasi fitur, logging, atau sistem modul yang mengonsumsi `IToolsSaktiModule`.

## Build dan artefak yang ditemukan

- Ada artefak Debug `.dll`, `.exe`, dan `.pdb` untuk Core, CorelBridge, UI, serta Launcher. Waktu modifikasi yang terlihat berada pada 21–22 Desember 2026.
- Ada beberapa artefak `obj/Release` berupa cache/markup compile, tetapi tidak ditemukan output DLL Release yang cukup untuk menyatakan konfigurasi Release berhasil.
- Pemeriksaan build baru tidak dijalankan: `msbuild` dan `dotnet` tidak ditemukan melalui PATH pada shell audit. Menjalankan MSBuild juga akan menulis ke `bin/obj`, bertentangan dengan batasan audit tanpa perubahan file.
- Karena itu **status build saat ini: artefak Debug historis tersedia; hasil build bersih/terkini tidak terverifikasi**. Keberadaan artefak tidak membuktikan source saat ini identik dengan source yang menghasilkan artefak tersebut.
- `git` juga tidak tersedia pada PATH, sehingga status perubahan working tree tidak dapat diperiksa.

## Masalah yang ditemukan

1. Tidak ada bukti docking native: tidak ditemukan host window handle, `SetParent`, pengaturan style/ukuran jendela, atau mekanisme lifecycle untuk menempelkan UI ke frame CorelDRAW. Ini diperlukan untuk membuktikan klaim “Native WPF Docker”.
2. Kode COM menggunakan `dynamic` tanpa isolasi adapter yang teruji; kegagalan anggota COM baru diketahui saat runtime.
3. Fungsi yang bernama mencari aplikasi berjalan juga membuat instance baru setelah lookup gagal. Perilaku ini dapat membuka aplikasi tanpa tindakan eksplisit dari pengguna.
4. Tidak ada pelepasan/ownership COM yang didefinisikan. Perilaku reference count dan kapan objek COM dilepas belum dirancang.
5. Pemeriksaan COM berjalan sinkron pada event UI; pemanggilan COM yang lambat dapat membekukan UI.
6. Core dan CorelBridge memuat tanggung jawab bridge yang tumpang tindih, sementara dependensi antarlapisan belum konsisten.
7. UI masih berupa satu kontrol generik bernama `UserControl1`; tombol menu/fitur belum terhubung ke implementasi.
8. Platform target masih AnyCPU dan dependensi/bitness CorelDRAW belum diverifikasi.
9. Belum ada hasil build terkini yang dapat direproduksi dan belum ada pengujian koneksi terhadap CorelDRAW 2026 yang terpasang.

## Rekomendasi arsitektur

Pertahankan satu aplikasi WPF sebagai entry point. Susun dependency flow satu arah: **Launcher → UI → Application/Core abstractions → Corel adapter** (atau UI dan adapter diinjeksi oleh composition root di Launcher). Hindari Core bergantung pada detail COM. Tempatkan kontrak seperti `ICorelApplicationConnection`, `ICorelDocumentService`, dan `ICorelSelectionService` di lapisan abstraksi; implementasi COM berada hanya di CorelBridge. UI berkomunikasi melalui ViewModel/command dan kontrak, bukan mengakses COM langsung.

Buat adapter COM yang menyatakan model koneksinya secara eksplisit (attach-only atau boleh launch), memvalidasi versi/kemampuan API, menangani COM exception, mengatur akses pada thread/apartment yang sesuai, dan mendokumentasikan ownership serta pelepasan objek. Untuk docking, pisahkan `DockerHost` WPF dari bridge Corel: host mengelola lifecycle, ukuran, posisi, dan integrasi window; bridge hanya mengelola objek aplikasi/dokumen. Pilih target platform setelah bitness dan dukungan API CorelDRAW 2026 diverifikasi. Tambahkan logging dan tes untuk lapisan non-COM serta tes integrasi pada mesin CorelDRAW khusus setelah ada persetujuan untuk tahap implementasi.

## Tahapan implementasi Native Docker

1. **Validasi lingkungan dan kontrak** — pastikan instalasi CorelDRAW 2026, ProgID/type library, versi API, bitness, model docking resmi yang didukung, dan lifecycle add-on/automation yang tersedia. Catat fakta vendor dan uji minimal read-only.
2. **Rapikan solution** — tentukan batas Core, UI, CorelBridge, dan Launcher; hilangkan placeholder/duplikasi setelah disetujui; tetapkan target platform/build dan dependency direction.
3. **Bangun adapter COM yang aman** — pisahkan attach dan launch, tambahkan validasi versi, error mapping, serialisasi akses COM, dan ownership/release yang jelas.
4. **Implementasikan shell dan lifecycle docker** — buat host WPF, integrasi dengan mekanisme docking yang didukung Corel, serta penanganan open/close/reload/resize tanpa mengubah konfigurasi Corel secara tak disengaja.
5. **Bangun UI berbasis fitur** — pecah dashboard dan menu menjadi View/ViewModel/command; hubungkan status dokumen/seleksi melalui layanan aplikasi.
6. **Verifikasi bertahap** — build Debug/Release bersih, tes unit untuk logika tanpa COM, lalu tes integrasi di CorelDRAW 2026 untuk koneksi, dokumen, seleksi, lifecycle docker, dan pemulihan dari kegagalan COM.
7. **Paket dan distribusi** — setelah perilaku stabil, tentukan packaging/deployment dan dokumentasikan prasyarat serta prosedur uninstall/rollback.

## Batas audit

Audit hanya membaca file dan artefak yang tersedia serta membuat laporan ini. Tidak ada file sumber, konfigurasi CorelDRAW, atau dependensi yang diubah. Tidak dilakukan build baru atau pengujian runtime COM. Klaim yang memerlukan inspeksi instalasi CorelDRAW/registry atau dokumentasi resmi dipisahkan sebagai hal yang belum diverifikasi.
