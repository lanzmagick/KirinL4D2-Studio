# KirinL4D2 Studio - roadmap

## v0.1 Prototaip
- Antaramuka Godot dan import GLB/glTF.
- Render 3D + kawalan putaran dan pemilihan survivor.
- Export ZIP disabled sehingga enjin boleh menyediakan addon sah.

## Fasa seterusnya
1. Uji rendering dan file picker Android 11+; integrasi SAF jika diperlukan.
2. Pengesahan GLB/glTF mesh, material dan tulang sedia ada.
3. Enjin ARM64 C++ build + GDExtension/Android bridge.
4. Auto body detection, skeleton retarget, bone weights dan animation test.
5. Source Model compile experiment; hasil MDL/VVD/VTX dan VTF/VMT yang sah.
6. ZIP export dengan addon validator; pengujian di L4D2.

**Tidak termasuk dalam skop:** fail VPK serta pengedaran model/tekstur berhak cipta tanpa kebenaran.


## Kemas kini Studio v0.2

Pemeriksa mesh/surface/vertex/triangle/skeleton/bone, orbit, zoom dan UI portrait-first sudah dikod. Belum disahkan runtime Android. Seterusnya ialah uji di Godot, sokongan pemilih fail Android SAF dan sambungan native validator dari Engine.
