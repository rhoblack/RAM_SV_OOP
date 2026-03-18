# Chapter 3 저자 핸드오프 노트

**작성자**: 기술 저자 (Sonnet)
**작성일**: 2026-03-18
**대상**: 총괄 편집장 → 리뷰 팀

---

## 산출물 목록

### 원고
| 파일 | 크기 | 상태 |
|------|------|------|
| `manuscripts/part3/chapter03.html` | ~1,200줄 | ✅ 완성 |

### 코드 예제
| 파일 | 스캐폴딩 | 내용 |
|------|----------|------|
| `code_examples/part3/chapter03_level1_frame.sv` | 90% | burst_write/read, 5개 TODO |
| `code_examples/part3/chapter03_level2_frame.sv` | 50% | A(동시)/B(보호)/C(에러주입) 3선택 |
| `code_examples/part3/chapter03_level3_coverage.sv` | 20% (코드제공) | covergroup + gap-fill TODO |
| `code_examples/part3/chapter03_pattern_examples.sv` | 10% (참조용) | Factory/Observer/Strategy + UVM 매핑 |

### SVG 다이어그램
| 파일 | 내용 |
|------|------|
| `figures/part3/chapter03_fig1.svg` | 스캐폴딩 감소 막대그래프 (L1~3-2) |
| `figures/part3/chapter03_fig2.svg` | 3일 성장 선형그래프 (LOC + 복잡도) |
| `figures/part3/chapter03_fig3.svg` | 커버리지 갭 시각화 (수평 막대) |

---

## 품질 체크리스트

### 기술 정확성
- [x] Level 1 `burst_write()` / `burst_read()` 시그니처 — RAMDriver 상속 구조 정확
- [x] Level 2 `FaultyRAMDriver.drive()` — `super.drive(tr)` 호출 순서 정확
- [x] Level 2 `ProtectedRAMDriver.drive()` — `$cast` 실패 처리 포함
- [x] Level 3 `RAMCoverGroup` — `covergroup` 내부 `sample_*` 변수로 간접 샘플링 (직접 신호 참조 대신)
- [x] Level 3 `RAMMonitor_Cov extends RAMMonitor` — `capture()` 오버라이드 + `$cast` 처리
- [x] 패턴 예제 — `TestcaseFactory::create()` static function 정확
- [x] UVM 매핑 테이블 — 교재 내 클래스명과 일치
- [x] `foreach({literal}[i])` 사용 없음 (Chapter 2 호환성 이슈 예방)
- [x] 모든 `fork...join_none` 패턴에 `join_none` 명시

### 교육 설계
- [x] 스캐폴딩 90% → 50% → 20% → 10% 점진 감소
- [x] Level 1: 개인 작업 (5 TODO)
- [x] Level 2: 2인 협력 (3 선택지)
- [x] Level 3: 팀 분석 (코드 없음, 질문 중심)
- [x] 3-2: 전체 발표 (패턴 재인식)
- [x] 5분 워밍업 체크리스트 (Chapter 1+2 복습)
- [x] 블룸 분류: Apply → Analyze → Evaluate → Create

### 심리적 안전
- [x] "여러분은 이미 이 패턴을 쓰고 있었습니다" 프레이밍 사용
- [x] Level 2: 3단계 힌트 구조 (자진, 확인, 거의완성)
- [x] Level 3: 코딩 없이 분석만 → Day 3 피로감 방지
- [x] UVM 매핑: "문법만 배우면 됩니다" 심리적 진입장벽 낮춤

### 형식
- [x] Chapter 1 CSS 스타일 상속 (커스텀 클래스 추가: `.level-badge`, `.choice-card`, `.hint-block`, `.pattern-card`, `.uvm-table`)
- [x] ASCII art 없음 — SVG 다이어그램 3개
- [x] 모든 aside 박스: 💡팁, ❓FAQ, 🎯면접, 📌강사팁, 🔍자체점검
- [x] 코드 블록에 `sv` 언어 태그 및 주석 한글 작성

---

## 기술 주의 사항 (리뷰어 필독)

### 1. `RAMCoverGroup` 간접 샘플링 패턴
```systemverilog
// covergroup이 클래스 멤버 변수를 참조 (신호 직접 참조 대신)
covergroup ram_coverage;
  cp_addr: coverpoint sample_addr { ... }  // sample_addr은 클래스 속성
endgroup

function void sample(RAMTransaction tr);
  sample_addr = tr.addr;   // 먼저 변수에 복사
  ram_coverage.sample();   // 그 후 샘플링
endfunction
```
이 패턴은 Questa Sim / VCS 모두에서 안전하게 동작합니다.
`coverpoint tr.addr` (직접 참조)는 시뮬레이터에 따라 지원이 다릅니다.

### 2. Level 2 시나리오 A — fork 타이밍 경고
`ConcurrentTestcase.run()`에서 학생이 동일한 주소에 동시 read/write를 하면
RAMScoreboard 검증 결과가 불확정할 수 있습니다.
HINT A-3에서 주소를 `addr[7:4] = 4'h0` (쓰기)와 `4'h1` (읽기)로 분리한 이유입니다.
강사가 이 점을 명시적으로 설명해야 합니다.

### 3. Level 3 커버리지 수치
`chapter03_fig3.svg`에 표시된 수치(write=100%, read=75%, burst=45%)는
`RAMBasicTestcase`만 실행했을 때의 예상값입니다.
실제 시뮬레이터 결과와 다를 수 있으므로 강사가 사전 시뮬레이션으로 확인 필요합니다.

### 4. `automatic` 키워드 — Level 1 프레임 누락 가능성
`tb_level1.initial`에서 모든 오브젝트 생성에 `automatic` 사용.
학생이 TODO 5를 구현할 때 `fork mon.run(); join_none` 내부 변수도 `automatic`으로
선언해야 한다는 점을 강사가 체크해야 합니다.

---

## 리뷰 요청 포인트

### Critical 확인 필요
1. **Level 3 `tb_level3` — 변수 스코프**: `tb_level3`의 `automatic` 선언이 모든 시뮬레이터에서 지원되는지 확인 (특히 Vivado Simulator)
2. **`RAMMonitor_Cov.capture()` 오버라이드**: `super.capture()`가 `RAMMonitor`의 `capture()`를 정확히 호출하는지 — Chapter 2 `RAMMonitor.capture()`가 `virtual function`으로 선언되었는지 확인 필요

### Major 검토 사항
1. Level 2 `MemProtectPolicy.is_write_allowed()` — 기본값이 `1'b1` (모두 허용): 학생이 TODO를 안 채우면 보호가 동작하지 않음. 의도적 설계이나, 기대 동작이 명확한지 확인
2. 3-2 UVM 매핑 테이블 — `observed_q[$] → uvm_analysis_port` 매핑이 지나치게 단순화되었는지 검토 (TLM 채널 vs. 단순 큐)
3. 3일 성장 그래프 (`fig2`) LOC 수치(40→150→300)가 실제 코드와 일치하는지 검토

### Minor
1. Level 2 힌트 블록의 `<details>/<summary>` HTML — 브라우저 호환성 확인
2. `.choice-grid` CSS의 `grid-template-columns: repeat(3, 1fr)` — 좁은 화면에서 레이아웃 깨짐 가능

---

## Chapter 2 → Chapter 3 연속성

| Chapter 2 클래스 | Chapter 3 사용 |
|-----------------|---------------|
| `RAMDriver` | `RAMDriver_L1 extends RAMDriver` (Level 1) |
| `RAMMonitor` | `RAMMonitor_Cov extends RAMMonitor` (Level 3) |
| `RAMScoreboard` | `RAMScoreboard_L1 extends RAMScoreboard` (Level 1) |
| `BaseTestcase` | `ConcurrentTestcase`, `MemProtectTestcase`, `ErrorInjectionTestcase` (Level 2) |
| `RAMBasicTestcase` | Level 3 `tb_level3`에서 직접 사용 |
| `RAMBurstTestcase` | Level 3 gap-fill에서 주석으로 포함 |

---

## 리뷰 팀 작업 요청

리뷰어별 담당:
- **기술 리뷰어**: Critical 1~2, Major 1~3 검토
- **초보자 독자**: Level 1 TODO 지시문 명확성, Level 2 선택지 카드 가독성
- **교육 설계자**: 블룸 분류 레벨 적절성, 시간 배분 (0.75h/1h/0.75h/1h)
- **심리전문가**: "이미 하고 있었다" 프레이밍 효과, Level 3 무코딩 전환 충격
- **강사**: 기술 주의 2번(fork 경쟁), 3번(커버리지 수치), 4번(automatic)

---

**상태**: Phase 3 리뷰 준비 완료
**다음 단계**: 리뷰 팀 병렬 리뷰 → Phase 4 종합 회의
