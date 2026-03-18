# Chapter 02 저자 수정 노트

**작성자**: 기술 저자 (Sonnet)
**수정일**: 2026-03-18
**기반 회의록**: `review_logs/chapter02_meeting.md`

---

## 수정 완료 항목

### 🔴 Critical

#### C1. virtual interface 명시 도입
- **HTML 2-2-4 Monitor 구현부**: `virtual interface`가 Monitor를 가능하게 한다는 💡팁 박스 신규 추가
  - 내용: "클래스에서 하드웨어 신호를 참조하려면 virtual interface 필수", Day 3 심화학습 예고
- **HTML 2-4절 강사팁 Day 3 미리보기**: "virtual interface 심화학습 — 여러 DUT에 동일한 검증 환경 재사용, dynamic interface 연결 패턴" 항목 명시 추가

---

### 🟡 Major (Priority 1)

#### M1. Monitor `automatic` task 선언 누락
- **`chapter02_example3.sv`**: `virtual task run()` → `virtual task automatic run()` 변경
- **HTML 코드 블록**: `virtual task` → `virtual task automatic` 변경
- 함께 run() 내부 `BaseTransaction tr` 앞 `automatic` 키워드 확인 (이미 존재, 유지)
- **주석 추가**: `// virtual task automatic: 루프 내 변수를 매 이터레이션마다 새로 할당`

#### M2. 배열 리터럴 `foreach({...}[i])` 구문 비호환 수정
- **`chapter02_example3.sv` 테스트 모듈 (쓰기 3회 루프)**: `foreach({8'hA0,...}[i])` → `begin/for(int i=0; ...)` 변경, 호환성 경고 주석 추가
- **`chapter02_example4.sv` RAMBasicTestcase 경계값 테스트**: 동일하게 `foreach({8'h00, 8'hFF}[i])` → `begin/for(int i=0; ...)` 변경

#### M3. `burst_len` 음수 방어 assert
- **`chapter02_example4.sv` RAMBurstTestcase.run() 진입부**: 두 개의 assert 추가
  ```sv
  assert (burst_len > 0) else $fatal(1, ...);
  assert (burst_len <= 256) else $fatal(1, ...);
  ```

#### M4. Monitor `capture()` 스캐폴딩 추가
- **`chapter02_example3.sv`**: capture() 메서드 상단에 스캐폴딩 주석 블록 추가 (힌트 4단계)
- **`chapter02_example3.sv`**: `/* [FILL IN] */` 주석 2개 삽입 (addr/we 대입, wdata/rdata 선택)
- **HTML 코드 블록**: 동일하게 `[스캐폴딩]` 힌트와 `/* [FILL IN] */` 주석 추가

#### M5. Scoreboard Step 2→3 전환 동기 문장
- **HTML Step 3 헤더 바로 위**: 새 💡팁 박스 추가
  - "Step 2는 정확성 확인, Step 3은 통계입니다" 핵심 문장 포함
  - Step 3이 필요한 실무적 이유(버그 재현을 위한 상세 로그) 설명

#### M6. `$cast` 본문 설명
- **HTML 2-2-3 RAMDriver 섹션 강사팁 바로 위**: 새 💡팁 박스 추가
  - `$cast(dest, src)` 동작 원리 설명
  - 택배 비유: "운송사 직원을 모든 직원 카테고리에서 특정 운송사 소속으로 확인하는 것"
  - 반환값(1=성공, 0=실패) 및 `if (!$cast(...))` 검사 필수 안내

---

## 수정하지 않은 항목

### 🟢 Priority 2 Major (M7~M10, Round 2)
- 난이도 급등 완충 강사팁, 스캐폴딩 레벨 변화 안내 등
- 시간 여유가 있을 때 별도 라운드로 진행 예정

---

## 파일별 변경 요약

| 파일 | 변경 내용 |
|------|---------|
| `manuscripts/part2/chapter02.html` | C1(virtual if 설명), M1(automatic task), M4(캡처 스캐폴딩), M5(Step2→3 전환), M6($cast 박스) |
| `code_examples/part2/chapter02_example3.sv` | M1(automatic task), M2(foreach→for), M4(캡처 스캐폴딩 주석) |
| `code_examples/part2/chapter02_example4.sv` | M2(foreach→for), M3(burst_len assert) |

---

**기술 리뷰어에게**: Critical C1 및 M1~M6 해결 여부 확인 요청드립니다.
**편집장에게**: 확인 완료 후 최종 승인 신청하겠습니다.
