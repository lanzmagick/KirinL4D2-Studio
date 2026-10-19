# KirinL4D2-Studio

Aplikasi studio karakter 3D untuk **Left 4 Dead 2**, dengan **Android** sebagai sasaran utama. Antaramuka dibina menggunakan Godot 4, manakala operasi berat akan menggunakan [KirinL4D2-Engine](https://github.com/lanzmagick/KirinL4D2-Engine) (C++ native).

## Status v0.2 - prototaip 3D viewer + model inspector

- Projek Godot + skrin utama.
- Pilihan lapan survivor (Nick, Ellis, Rochelle, Coach, Bill, Zoey, Francis, Louis).
- Paparan jumlah mesh, surface, vertices, triangles, skeleton dan bones sedia ada.
- Auto framing kamera, zoom dan putaran sentuhan/mouse; layout portrait-first.
- Import/preview glTF/GLB menggunakan Godot GLTFDocument, putar model melalui sentuhan atau mouse.
- Butang Export ZIP sengaja dinyahaktif sehingga integrasi enjin dan compiler benar-benar tersedia.

**Belum siap:** fail picker yang diuji pada Android/SAF, import OBJ/FBX/PMX/VRM, auto-rigging, skeleton L4D2, penjana material, compiler Source, sambungan C++ GDExtension, pemasangan APK keluaran, eksport ZIP terus dari APK. Prototaip ini **belum** boleh menghasilkan addon L4D2 yang boleh dimainkan.

## Cara buka projek

1. Pasang Godot 4.3 atau lebih baharu (Compatibility renderer).
2. Import `project.godot` ke editor Godot.
3. Jalankan scene utama `res://scenes/main.tscn`.
4. Cuba fail GLB/glTF yang boleh diakses oleh aplikasi.

Pada Android 11+, akses fail luaran terikat kepada scoped storage; fungsi FileDialog projek ini masih perlu diuji dan mungkin memerlukan Android Storage Access Framework (SAF).

## Matlamat projek

`Import model anime → Deteksi/rigging → Skin/material → Compile L4D2 → Validasi → ZIP`

Pengguna mempunyai tool berasingan untuk menukarkan ZIP kepada VPK, jadi aplikasi ini **tidak** akan membuat VPK secara automatik.

Pautan: [KirinL4D2-Engine](https://github.com/lanzmagick/KirinL4D2-Engine)

Lihat `docs/ROADMAP.md` untuk fasa kerja.


## Kemas kini v0.2
- Default viewport portrait 720x1280 untuk aliran kerja Android.
- Pemeriksa GLB/glTF **tidak membina rig baharu**; ia cuma membaca struktur model sedia ada.
- KirinL4D2-Engine v0.2 sudah ada validator addon melalui CLI tetapi **belum dihubungkan** ke aplikasi Android.
- FileDialog/SAF, Godot import dan runtime Android masih perlu diuji pada peranti.
