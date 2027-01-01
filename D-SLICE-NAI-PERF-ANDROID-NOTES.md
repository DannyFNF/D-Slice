# D-Slice-NAI — รอบที่ 4 (Performance Max + Android)

ต่อยอดจาก Round 3 (`D-SLICE-NAI-ROUND3-NOTES.md`) ยังคงคงแบรนด์ D-Slice ทุกประการ
ไม่เปลี่ยนชื่อเอนจิน โลโก้ หรือสีม่วงหลัก

## คำขอรอบนี้ → สิ่งที่ทำ

| คำขอ | การนำไปทำ |
|---|---|
| เอา Android version | Pipeline Android มีอยู่แล้วใน `.github/workflows/main.yml` (job `BuildMobile` → `android`, buildArgs `android`, เก็บ APK ที่ `export/release/android/bin/app/build/outputs/apk/release/*.apk`); รอบนี้ตรวจ readiness: keystore ติดตามใน repo, `TOUCH_CONTROLS_ALLOWED`/`extension-haptics` เปิดสำหรับ mobile, cache library แยก `mobile-cache` |
| ทำให้ engine ทรงพลังสุดเท่าที่ Haxe ทำได้ | (1) parse cache ขนาดจำกัดซ้ำไม่ parse JSON รอบเดิม (2) หน้าต่าง GC ปิดระหว่าง build ชาร์ตเมื่อเปิด `disableGC` (3) ตัด Eseq string-format ออกจาก release build (`#if debug`) (4) container pre-sized / vector ตามเลน (5) ใช้ค่า release ที่ Project.xml มีอยู่แล้ว: `analyzer-optimize`, `HXCPP_GC_GENERATIONAL`, `HXCPP_GC_BIG_BLOCKS`, `FLX_NO_DEBUG`, `MULTITHREADED_LOADING` (cpp) |
| โหลด 1,000,000 ภายใน 1 วินาที | ตั้งเป้า telemetry `chartTargetNps = 1,000,000 nps`; `ChartStats` วัด nps จริงแล้วเทียบเป้า แสดงบน loading screen / หน้า Song Load Menu / console |

### ความจริงเรื่องตัวเลข 1,000,000 nps

- 1,000,000 nps คือ **เป้าวัด throughput** ที่ตั้งใน telemetry (`PASS / BELOW TARGET`)
- จำนวนโน้ตจริงต่อวินาทีขึ้นกับ CPU/RAM ของเครื่อง โดยเฉพาะ Android ที่อ่อนกว่า desktop; โค้ดไม่ล็อกจำนวนโน้ตและลด allocation ใน hot path ให้มากที่สุดเท่าที่ Haxe/hxcpp ทำได้
- `Song` parse cache ช่วยให้การโหลดซ้ำ (replay, กลับมาเล่นซ้ำจาก freeplay) เข้าใกล้ 0 วินาทีของส่วน JSON parse

## ไฟล์รอบนี้

- `source/backend/Song.hx` — `chartCache` (LRU 16 desktop / 4 mobile), `clearChartCache()`, บันทึก cache-hit ลง `ChartStats`
- `source/backend/ChartStats.hx` — target default 1,000,000 nps, `parseCacheHit`, บรรทัด `[CACHED PARSE]`
- `source/backend/ClientPrefs.hx` — `chartTargetNps` default 1,000,000
- `source/states/PlayState.hx` — GC window รอบ `generateSong()`; ปิด verbose console logging ใน release; `strumTimeVector` ขนาดตามเลน (จากรอบ 3)

## Android build (GitHub Actions)

- Workflow: `BuildMobile` matrix `Android` บน `macos-15`, `lime build android`
- Artifact name: `H-Slice+JS_0.2.4_android` (APK)
- ต้องรอ `Mobile / Build` cache job (macOS runner queue บน free tier อาจนาน) แล้ว Android job ถึงจะเริ่ม
- ถ้าต้องการ build ด้วยมือเครื่องแม่: `sh setup/mobile.sh` แล้ว `haxelib run lime build android -release`

## ปรับแต่งได้ใน ClientPrefs

- `crazyLoading` — เอฟเฟกต์จอโหลดบ้าคลั่ง (default true)
- `showChartStats` — แสดงสถิติชาร์ต (default true)
- `chartTargetNps` — เป้า nps (default 1,000,000)
- `disableGC` — ปิด GC ระหว่างโหลดชาร์ตเพื่อลงอาการคา
