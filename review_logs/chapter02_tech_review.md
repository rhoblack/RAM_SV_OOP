# Chapter 02 기술 리뷰

**리뷰어**: 기술 리뷰어 (Haiku)
**리뷰일**: 2026-03-18
**대상**: `manuscripts/part2/chapter02.html` + `code_examples/part2/chapter02_*.sv`

---

## 1. $cast 패턴 정확성

- `RAMDriver.drive()` (example2:104): `if (!$cast(ram_tr, tr))` — 정확. 반환값 체크 후 `$fatal` 패턴은 UVM 표준과 일치.
- `RAMScoreboard_v2.check()` (example3:114): 동일 패턴 — 정확.
- `RAMScoreboard.check()` (example3:163): 동일 패턴 — 정확.
- **평가**: $cast 사용 모두 기술적으로 올바름. 교육적으로도 적절.

## 2. Scoreboard 3단계 RTL 모델 일치성

- **Step 1** (BaseScoreboard): 단순 `expected.data === observed.data` 비교 — 정확.
- **Step 2** (RAMScoreboard_v2): `mem_model[0:255]` 초기값 `8'h00` — `ram_dut`의 리셋 동작(`mem[i] <= 8'h00`)과 일치. 쓰기 시 모델 업데이트, 읽기 시 비교 로직 정확.
- **Step 3** (RAMScoreboard): Step 2 확장으로 통계/로그 추가 — 정확. `transaction_seq` 중복 증가 없이 올바르게 동작.

## 3. 시뮬레이터 호환성

- **Questa/VCS**: 호환 문제 없음.
- **Xcelium**: 헤더에 `Questa / VCS`만 명시. Xcelium 미언급.

### 호환성 이슈

- 🟡 **Major**: `foreach ({8'hA0, 8'hB1, 8'hC2}[i])` (example3:250, example4:103) — 인라인 배열 리터럴 foreach는 일부 시뮬레이터(구버전 VCS, Xcelium)에서 지원 불가. 저자도 핸드오프에서 인지. **실제 코드에서는 별도 배열 선언 후 foreach로 우회 처리되어 있으나**, HTML 교재 본문에서도 이 제한을 언급하면 좋겠음.
- 🟢 **Minor**: `automatic` 키워드를 `begin` 블록 내에서 사용 (example3:49) — IEEE 1800-2012 이후 표준. 현대 시뮬레이터 모두 지원.

## 4. 코드 품질

- 🟢 네이밍 일관성 우수: `BaseXxx` → `RAMXxx` 패턴 통일.
- 🟢 `wait_clk()` 유틸리티를 BaseDriver에 배치 — 코드 중복 방지 적절.
- 🟢 `copy()` 메서드 오버라이드에서 추가 필드(`burst_len`, `setup_cycles`) 포함 — 정확.

### 이슈

- 🟡 **Major**: `RAMMonitor.run()` (example3:48-53)에서 `begin` 블록 내 `BaseTransaction tr` 선언 시 `automatic` 키워드 누락. HTML 본문(line 839-840)에서는 `automatic`을 명시하고 FAQ에서도 설명하지만, **실제 .sv 파일에는 `automatic` 없음**. `tb_monitor_scoreboard` 모듈이 `module`(기본 static)이므로, `begin` 블록 내 변수가 static으로 취급될 수 있음. `forever` 루프에서 매 iteration마다 동일 핸들을 재사용하게 되어 큐에 저장된 이전 참조가 덮어씌워질 위험.
- 🟢 **Minor**: `RAMDriver.drive()`에서 `#1` 셋업 마진 — 실무적으로 적절하나, 교재에서 `#1`의 시간 단위(ns vs timescale 의존)를 한 줄 언급하면 좋겠음.

## 5. 완전성 (실행 가능 여부)

- 각 example에 독립 testbench 모듈 포함 (`tb_base_classes`, `tb_ram_driver`, `tb_monitor_scoreboard`, `tb_testcase_polymorphism`, `tb_top`) — 우수.
- 컴파일 순서 명시 (example5 헤더) — 우수.
- `$finish` 포함, 타임아웃 가드(example5:87-91) — 우수.

### 이슈

- 🟡 **Major**: `RAMBurstTestcase.run()` (example4:156)에서 `base_addr + i`가 8비트 `logic [7:0]`에 담기는데, `base_addr = $urandom_range(0, 255 - burst_len)` (line 149)로 오버플로우 방지. 하지만 `burst_len`이 0이면 `$urandom_range(0, 255)`가 되고 `for` 루프가 실행 안 됨 — 문제 없음. 다만 `burst_len`이 음수일 경우 `$urandom_range` 동작이 시뮬레이터마다 다를 수 있음. 생성자에서 `burst_len` 범위 검증 추가 권장.

## 6. 교육성

- 🟢 스캐폴딩 수준 적절 (50% → 30% → 20% → 50% 점진적 변화).
- 🟢 택배 비유 일관성 우수.
- 🟢 Scoreboard 3단계 점진적 구현 — 교육적으로 효과적.

---

## 종합 판정

| 항목 | 등급 |
|------|------|
| 기술 정확성 | ⭐⭐⭐⭐ |
| 시뮬레이터 호환 | ⭐⭐⭐ |
| 코드 품질 | ⭐⭐⭐⭐ |
| 완전성 | ⭐⭐⭐⭐ |
| 교육성 | ⭐⭐⭐⭐ |

## 이슈 요약

| # | 등급 | 위치 | 내용 |
|---|------|------|------|
| 1 | 🟡 Major | example3:49 | `automatic` 키워드 누락 — HTML과 .sv 불일치 |
| 2 | 🟡 Major | example3:250, example4:103 | `foreach` 인라인 리터럴 호환성 경고 필요 |
| 3 | 🟡 Major | example4:149 | `burst_len` 범위 검증 없음 (음수 방어) |
| 4 | 🟢 Minor | example2:125 | `#1` 시간 단위 설명 추가 권장 |
| 5 | 🟢 Minor | HTML 헤더 | Xcelium 호환성 미언급 (Questa/VCS만 표기) |

**Critical: 0 / Major: 3 / Minor: 2**
