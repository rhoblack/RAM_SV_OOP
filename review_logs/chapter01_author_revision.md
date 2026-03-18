# Chapter 01 저자 수정 내역

**수정자**: 기술 저자 (Sonnet)
**수정일**: 2026-03-18
**기반**: `review_logs/chapter01_meeting.md` 수정 지시

---

## Critical 수정 (2건 완료)

### C1. example3.sv — Vivado 호환성 표기 수정
- **조치**: 옵션 A 적용
- **변경**: 파일 헤더 6번째 줄
  - Before: `// 도구 호환: Vivado / Questa / VCS`
  - After:  `// Simulator: Questa / VCS (Vivado xsim ref 지원 제한)`
- **파일**: `code_examples/part1/chapter01_example3.sv:6`

### C2. example3.sv — 읽기 검증 타이밍 수정 (2차 수정 포함)

**1차 수정** (이전 라운드):
- Monitor를 `observe_write()` / `observe_read()` 두 메서드로 분리
- 읽기: `@(posedge clk)` 후 `@(negedge clk)` 순서로 rdata 갱신 후 샘플링
- Testbench: `scb.check_read(last.addr, last.data)` (Monitor 수집값 사용)

**2차 수정** (이번 라운드) — race condition 최종 해소:
- **문제**: 읽기 시퀀스에서도 `fork-join` 사용 → Driver와 Monitor가 같은 posedge N+1을 잡음
  → Monitor가 posedge N+1에서 `@(negedge clk)` 대기 → negedge N+1에서 rdata 샘플링
  → RAM은 posedge N+1에서 rdata를 갱신하므로, negedge N+1은 아직 이전 값 (race condition)
- **조치**: 읽기 시퀀스의 `fork-join` 제거 → 순차 호출로 변경
  ```
  drv.drive(...)           // Step 1: posedge N+1에서 we=0, addr 설정 후 반환
  mon.observe_read(...)    // Step 2: 이후 posedge N+2(rdata 갱신) → negedge N+2 샘플링
  ```
- **타이밍 다이어그램**: TB 헤더 주석을 상세 사이클 설명으로 업데이트
- **파일**: `code_examples/part1/chapter01_example3.sv`

**쓰기 시퀀스 fork-join 유지 이유**:
- Driver(posedge N에서 신호 설정)와 Monitor(negedge N에서 샘플링)는 서로 다른 에지를 사용
- 동시 시작해도 Monitor가 negedge를 기다리므로 신호가 안정된 후 샘플링 → race condition 없음

---

## Priority 1 Major 수정 (4건 완료)

### M1. 1-2절 스캐폴딩 파일 추가
- **조치**: 별도 스캐폴딩 파일 신규 생성
- **파일**: `code_examples/part1/chapter01_example2_scaffold.sv` (신규)
- **내용**: `TODO 1~4` 주석으로 수강생이 직접 채울 부분 명시
  - TODO 1: addr 프로퍼티
  - TODO 2: is_write 프로퍼티
  - TODO 3: new() 생성자 본문
  - TODO 4: print() 메서드 본문
- **완성 코드 참조**: `chapter01_example2.sv` (기존 유지)

### M2. 1-1→1-2 브릿지 토론 질문 추가
- **위치**: `manuscripts/part1/chapter01.html` — 1-2절 도입부, `h3 1-2-1` 바로 위
- **추가 내용**: `aside.interview` 박스 "🎯 생각해보기 (약 1분)"
  - "재사용하고 싶었던 부분"과 "자동화하면 좋을 부분" 두 가지 질문
  - "이 질문의 답이 곧 OOP가 하는 일" 연결 문장

### M3. 강사팁 라이브 코딩 가이드 추가
- **위치**: `manuscripts/part1/chapter01.html` — 기존 1-2절 `📌강사팁` 교체
- **추가 내용**: 4단계 라이브 코딩 순서
  1. 빈 class 선언만 → 컴파일 확인
  2. addr, data 프로퍼티 추가 → 컴파일 확인
  3. new() + 객체 생성 → 실행 확인
  4. print() 메서드 → 최종 확인
- 기존 완료 기준 텍스트는 강사팁 말미에 유지

### M4. OOP 코드 길이 오해 반박 팁 추가
- **위치**: `manuscripts/part1/chapter01.html` — 1-3절, 기존 "아키텍처 전체 외울 필요 없습니다" 팁 바로 앞
- **추가 내용**: `aside.tip` 박스 "💡 팁 — 'OOP 코드가 더 긴 것 아닌가요?'"
  - 절차형 ~150줄 vs OOP ~120줄 수치 제시
  - 핵심: 길이가 아닌 재사용성 차이 강조
  - "오늘 한 번 작성하면 앞으로 계속 씁니다" 메시지

---

## Priority 2 Major 수정 (모두 완료)

| 항목 | 조치 |
|------|------|
| fork-join 설명 주석 | `example3.sv` TB의 fork 앞에 "두 task를 동시에 시작하고 둘 다 끝날 때까지 대기" 주석 추가 |
| 캡슐화 public 주석 | `example3.sv` Transaction 클래스에 "// 단순화를 위해 public" 이미 포함 (C2 수정 시 함께 처리) |
| `$` 인덱스 주석 | `example3.sv:98` `observed_txns.push_back(t);` 줄에 "// 큐에 저장 ($ = 마지막 인덱스)" 포함 |
| 1-3절 FAQ 추가 | "상속을 안 쓰면 어떻게 되나요?" FAQ 박스 추가 (면접 팁 바로 위) |
| 1-4절 시간 표기 | `h2` 제목에 `(약 15~20분)` 표기 추가 |

---

## 수정 후 파일 목록

| 파일 | 상태 |
|------|------|
| `manuscripts/part1/chapter01.html` | 수정 완료 |
| `code_examples/part1/chapter01_example3.sv` | 수정 완료 (C1+C2) |
| `code_examples/part1/chapter01_example2_scaffold.sv` | 신규 생성 (M1) |
| `code_examples/part1/chapter01_example1.sv` | 변경 없음 |
| `code_examples/part1/chapter01_example2.sv` | 변경 없음 |
| `code_examples/part1/chapter01_example4.sv` | 변경 없음 |
| `figures/part1/chapter01_fig1.svg` | 변경 없음 |
| `figures/part1/chapter01_fig2.svg` | 변경 없음 |

---

## 잔여 이슈

없음. Critical 및 Priority 1 Major 전항목 해소 완료.
