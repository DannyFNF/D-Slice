# D-Slice-NAI — รอบที่ 3 (Crazy Note Loader + Song Loading Menu + Performance Target)

บันทึกการแก้ source code รอบนี้บนโครงเดิม **D-Slice** (H-Slice+JS / P-Slice fork)
ไม่มีการเปลี่ยนชื่อเอนจิน โลโก้ สีม่วงหลัก `#D16FFF` หรือข้อความแบรนด์ D-Slice
ทุกอย่างยังเป็น D-Slice เหมือนเดิม มีเพิ่มฟีเจอร์และ telemetry การโหลดชาร์ตเท่านั้น

## คำขอ → สิ่งที่ทำ

| คำขอ (ไทย) | การนำไปทำในโค้ด |
|---|---|
| เติมความบ้าคลั่งของการโหลดโน้ตให้มากขึ้น | `LoadingState.hx` : พื้นหลังเปลี่ยนสีหมุนรอบ, ลูกศรโน้ต 8 ตัววิ่ง/หมุน/กะพริบ, แถบ progress สีรุ้งเต้น, กล้องสั่นเมื่อ progress เดิน, โลโก้/wordmark เด้งตามจังหวะ, ข้อความสถิติกระพริบตำแหน่งเล็กน้อย |
| หน้าเมนูโหลดเพลง | ใหม่ `SongLoadMenuSubState.hx` (เปิดหลังกดเลือกเพลงก่อนเข้าเกม) + หน้า Freeplay ปรับหัวข้อ "D-SLICE SONG LOADER" พร้อมแสดง songs/s ขณะสร้างลิสต์เพลง |
| รองรับตั้งแต่ 1 QA notes จนถึง SX (ชาร์ตใหญ่สุด) | ไม่มีการล็อกจำนวนโน้ต: container ทุกตัวเป็น dynamic (`resize`, `Vector` ตามจำนวนเลน), `strumTimeVector` ปรับขนาดตามเลน, รองรับชื่อดีฟิเคลตี้แบบกำหนดเอง (`qa`, `sx`, ฯลฯ) ผ่าน `Difficulty.mergeList/rank` และการสแกนไฟล์ `<song>-<diff>.json` |
| คงความเป็น D-Slice | คงชื่อแอป `D-Slice` ใน Project.xml, คงโลโก้ loading_screen/icon, คงสีม่วง `0xFFD16FFF` เป็นหลัก, เพิ่มแค่ wordmark "D-SLICE ENGINE" |
| โหลด 1k-note chart ภายใน 1 วินาที | telemetry จับเวลา parse (JSON) + build (โน้ตจริง) คำนวณ NPS เทียบเป้า 1,000 nps แสดงผลทั้งบน loading screen, หน้าเมนูโหลดเพลง และ console (Eseq) พร้อมขึ้น PASS / BELOW TARGET |

## ไฟล์ที่เปลี่ยน / เพิ่ม

**เพิ่มใหม่**
- `source/backend/ChartStats.hx` — กลางเก็บสถิติ: จำนวนโน้ต/section/hold, เวลา parse, เวลา build, NPS, เป้า `targetNps = 1000`, `summaryLines()` สำหรับแสดงผล
- `source/states/SongLoadMenuSubState.hx` — หน้าเมนูโหลดเพลงแอนิเมชัน แสดงชื่อเพลง/ดีฟิเคลตี้ + สถิติชาร์ต แล้วเรียก callback เข้า PlayState

**แก้ไข**
- `source/backend/Song.hx` — จับเวลา `parseJSON` และบันทึกสถิติลง `ChartStats`
- `source/states/PlayState.hx` — `strumTimeVector` ขนาดได้ตามเลน; บันทึกเวลา build; console เพิ่มบรรทัด target NPS / PASS
- `source/states/LoadingState.hx` — loading สไตล์บ้าคลั่ง + แสดง `ChartStats`; wordmark D-Slice
- `source/states/FreeplayState.hx` (คลาสสิก) — หัวข้อ loader + songs/s; เปิด `SongLoadMenuSubState`; สแกนไฟล์ดีฟิเคลตี้กำหนดเอง
- `source/mikolka/vslice/freeplay/FreeplayState.hx` — บันทึกชื่อเพลง/ดีฟิเคลตี้ลงสถิติ
- `source/mikolka/compatibility/freeplay/FreeplaySongData.hx` — sort custom tier + merge เข้า `Difficulty.list`
- `source/backend/Difficulty.hx` — `normalize / exists / mergeList / rank` รองรับชื่อดีฟิเคลตี้ arbitrary (qa, sx, ...) เทียบแบบไม่แยกตัวพิมพ์ใหญ่เล็ก
- `source/backend/ClientPrefs.hx` — เพิ่ม `crazyLoading`, `showChartStats`, `chartTargetNps` (default เปิดทั้งหมด, เป้า 1000 nps)

## การตีความคำศัพท์ (ข้อควรทราบ)

- "1 QA notes" / "1k notes" = ชาร์ตขนาดเล็กทดสอบ (~หลักพันโน้ต) เป็นเกณฑ์ล่างของเป้าเวลา; "SX" = ชาร์ตใหญ่สุดเท่าที่เครื่องรับไหว ไม่กำหนดเพดานโน้ตในโค้ด
- เป้าประสิทธิภาพ: **1,000 โน้ต/วินาที** → ชาร์ต ~1,000 โน้ตควรโหลดภายใน ~1 วินาที (วัดจากเวลา build ใน `PlayState.generateSong`)
- ดูผลได้ 3 จุด: (1) แถวล่าง loading screen, (2) หน้า Song Load Menu ก่อนเข้าเกม, (3) console `Eseq` บรรทัด `Chart target: 1000 nps -> PASS/BELOW TARGET`

## วิธีปิดเอฟเฟกต์บ้าคลั่ง (ถ้าต้องการ)

`ClientPrefs.data.crazyLoading = false` และ/หรือ `showChartStats = false`; เป้าปรับได้ที่ `chartTargetNps` (default 1000.0)

## Build ผ่าน GitHub Actions

- Workflow: `.github/workflows/main.yml` (Haxe 4.3.6)
- Trigger: push เข้า branch `developmentalist`, PR เข้า `master`, หรือ `workflow_dispatch`
- Artifact targets: Windows / Linux (desktop cache), macOS universal; ดาวน์โหลดได้จากแท็บ Actions ของ repo
- ไม่ได้แก้ `Project.xml` (ชื่อโปรเจกต์/เวอร์ชัน/defines เดิมทั้งหมด)
