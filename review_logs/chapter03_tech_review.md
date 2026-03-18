# 기술 리뷰 — Chapter 03

**리뷰어**: 기술 리뷰어 (Technical Reviewer)
**대상**: `manuscripts/part3/chapter03.html` + 코드 4개 + SVG 3개
**일시**: 2026-03-18

---

## 종합 평가

| 항목 | 평점 | 비고 |
|------|------|------|
| 기술 정확성 | ⭐⭐⭐⭐ (4/5) | Major 2건 존재, Critical 없음 |
| 코드 완전성 | ⭐⭐⭐⭐ (4/5) | 모든 코드 컴파일 가능 구조, 의존성 명확 |
| 교재-코드 일관성 | ⭐⭐⭐⭐ (4/5) | fig3 수치와 본문 수치 불일치 1건 |
| 시뮬레이터 호환성 | ⭐⭐⭐⭐⭐ (5/5) | Questa/VCS 호환 확인, Vivado 제한 명시됨 |

---

## 발견 사항

### 🔴 Critical (목표: 0개)

**모두 검증됨 — Critical 이슈 0건**

1. **`tb_level3`의 `automatic` 변수 — Vivado xsim 호환성?**
   - 검증 결과: `chapter03_level3_coverage.sv:131~135`에서 `automatic` 변수를 `initial` 블록 내부에서 사용. 이는 IEEE 1800-2012 표준 준수이며, Questa/VCS에서 정상 동작. Vivado xsim은 `covergroup`을 지원하지 않으므로 레벨 3 자체가 Questa/VCS 전용으로 명시되어 있음 (파일 헤더 line 6: `호환: Questa Sim / VCS`). **문제 없음.**

2. **`RAMMonitor_Cov.capture()` → `super.capture()` — Chapter 2 virtual function 선언 확인?**
   - 검증 결과: `chapter02_example1.sv:134`에서 `BaseMonitor.capture()`가 `virtual function BaseTransaction capture()`로 선언됨. `chapter02_example3.sv:36`에서 `RAMMonitor.capture()`가 `virtual function BaseTransaction capture()`로 오버라이드됨. `chapter03_level3_coverage.sv:107`에서 `RAMMonitor_Cov.capture()`가 `virtual function BaseTransaction capture()`로 재오버라이드하며 `super.capture()`를 호출. **virtual 체인 정상. 문제 없음.**

### 🟡 Major (목표: ≤3개)

**Major 이슈 2건 발견**

#### M-1. HTML 본문 커버리지 수치와 fig3 SVG 수치 불일치

- **위치**: `chapter03.html:439` vs `figures/part3/chapter03_fig3.svg:26`
- **본문** (line 439): `cp_burst : 25.0%` — "단일 트랜잭션만 커버됨"
- **fig3 SVG** (line 26): burst 바가 `width="225"` (전체 500 중) = **45%** 표시, 질문 텍스트(line 45)에도 `burst=45%`로 표기
- **문제**: 본문은 25%, SVG는 45%로 수치가 불일치합니다.
- **원인 추정**: 본문은 `cp_burst` coverpoint만의 커버리지(bins 4개 중 1개 = 25%)를 표시하고, SVG는 burst 관련 전체 cross coverage를 포함한 수치일 가능성. 그러나 학생 입장에서 혼란을 야기합니다.
- **권고**: 본문과 SVG의 수치를 통일하세요. 본문 cp_burst=25%가 정확하다면 SVG의 burst 바도 25%로 수정. 또는 SVG가 다른 메트릭을 보여주는 것이라면 라벨을 명확히 구분하세요.

#### M-2. Level 2 시나리오 A — fork 내 동일 Driver 동시 호출 시 Scoreboard 불확정성

- **위치**: `chapter03_level2_frame.sv:193~241` (HINT A-3)
- **문제**: 시나리오 A의 HINT A-3에서 두 fork 스레드가 **동일한 `drv` 인스턴스**의 `drive()` 메서드를 동시에 호출합니다. `RAMDriver.drive()`는 `vif.cs`, `vif.addr`, `vif.we`, `vif.wdata`를 순차적으로 설정하는데, 두 스레드가 같은 virtual interface를 동시에 드라이브하면 **시그널 경합(race condition)**이 발생합니다.
- **HINT에서의 완화**: `repeat(2) @(posedge drv.vif.clk)` 간격과 1클럭 오프셋으로 시간 분리를 시도하지만, 정확히 동일 클럭에서 두 drive()가 실행될 가능성이 남아 있습니다.
- **권고**: (1) HINT에 "실제로 동시 접근 시 경합이 발생할 수 있음"을 명시적으로 경고하거나, (2) 두 스레드에 별도 Driver 인스턴스를 사용하는 방안을 제시하거나, (3) "이 시나리오의 학습 목표는 경합 문제를 인식하는 것"이라고 교재에 명시하세요.

### 🟢 Minor

#### m-1. HTML 본문 `foreach` 구문 호환성 경고 누락

- **위치**: `chapter03.html:483`
- **내용**: 본문 코드 블록에 `foreach ({8'h55, 8'hAA, 8'h00, 8'hFF}[i])`가 표시됨. Chapter 02 코드(example3 line 261, example4 line 102)에서는 이 구문의 시뮬레이터 호환성 경고를 주석으로 명시했으나, Chapter 03에서는 누락.
- **권고**: 해당 코드 블록 아래에 호환성 주의사항을 추가하거나, 배열 변수 선언 후 for 루프 방식으로 변경.

#### m-2. `chapter03_level1_frame.sv` — `RAMBurstTestcase_L1.run()`에서 `drv.reset()` 누락

- **위치**: `chapter03_level1_frame.sv:106~128`
- **내용**: `RAMBurstTestcase_L1.run()` 내에서 `drv.reset()`이 호출되지 않음. `BaseTestcase.setup()`에서 `drv.reset()`을 호출하지만, `execute()` 대신 직접 `run()`만 호출하는 학생이 있을 수 있음.
- **심각도**: 매우 낮음. `tb_level1`의 TODO 5가 `tc.execute()`를 안내하고 있어 정상 경로에서는 문제 없음.

#### m-3. `chapter03_pattern_examples.sv:63` — `typedef function` 문법

- **위치**: `chapter03_pattern_examples.sv:63`
- **내용**: `typedef function void callback_t(BaseTransaction tr);` — SystemVerilog에서 function pointer typedef는 표준이 아닙니다. 이 코드는 주석 설명용으로만 사용되고 실행되지 않으므로 기능상 문제는 없지만, 학생이 실행하려 하면 컴파일 에러가 발생합니다.
- **권고**: 주석으로 전환하거나 `// typedef function void callback_t(...)  // 의사 코드`로 명시.

#### m-4. UVM 매핑 단순화 적절도

- **검토 결과**: `chapter03.html:655~667`의 UVM 대응표는 적절하게 단순화되어 있음. `BaseTestcase → uvm_test / uvm_sequence`로 이중 매핑한 것이 정확합니다(테스트케이스는 test에, 시나리오 run()은 sequence에 대응). `observed_q[$] → uvm_analysis_port (TLM)` 매핑도 개념적으로 정확. **문제 없음.**

---

## 코드별 검증 요약

| 파일 | 컴파일 구조 | 의존성 | 판정 |
|------|------------|--------|------|
| `chapter03_level1_frame.sv` | OK | ch02_example1~4 필요 (헤더에 명시) | PASS |
| `chapter03_level2_frame.sv` | OK | ch02_example1~4 필요 | PASS (M-2 참고) |
| `chapter03_level3_coverage.sv` | OK | ch02_example1~4 필요, Questa/VCS 전용 | PASS |
| `chapter03_pattern_examples.sv` | 부분 OK | line 63 typedef 비표준 (m-3) | PASS (실행 코드 아님) |

## SVG 검증 요약

| 파일 | 내용 정확성 | 크기 | 판정 |
|------|------------|------|------|
| `chapter03_fig1.svg` | OK — 스캐폴딩 비율 정확 | 800x260 | PASS |
| `chapter03_fig2.svg` | OK — 3일 진화 그래프 적절 | 800x320 | PASS |
| `chapter03_fig3.svg` | burst=45% 수치가 본문 25%와 불일치 | 800x300 | **M-1 참고** |

---

## 권고사항

### 기술 저자에게

1. **[M-1 수정 필수]** `chapter03_fig3.svg`의 burst 바 수치를 본문 `cp_burst: 25.0%`와 일치시키거나, 본문 수치를 SVG에 맞춰 조정하세요. 학생이 분석 과제에서 혼란을 겪을 수 있습니다.
2. **[M-2 수정 권장]** 시나리오 A의 fork 경합 문제에 대해 교재 본문 또는 코드 주석에 경고/학습 포인트를 추가하세요.
3. **[m-3 수정 선택]** `chapter03_pattern_examples.sv:63`의 `typedef function`을 주석 처리하세요.

### 다음 단계를 위한 권고

- Chapter 03은 전반적으로 기술적으로 정확하며, Chapter 01~02 코드와의 연속성이 잘 유지되어 있습니다.
- 커버리지 구조(`RAMCoverGroup`)와 패턴 예제(`TestcaseFactory`, `RAMVerificationEnv`)가 교육적으로 적절합니다.
- M-1, M-2 수정 후 최종 승인 진행을 권장합니다.
