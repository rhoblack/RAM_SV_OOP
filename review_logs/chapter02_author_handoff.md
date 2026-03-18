# Chapter 02 저자 핸드오프 노트

**작성자**: 기술 저자 (Sonnet)
**작성일**: 2026-03-18
**대상 챕터**: Chapter 2 — SystemVerilog OOP로 RAM 검증 설계하기 (Part 2, Day 2)

---

## 산출물 목록

### HTML 원고
- `manuscripts/part2/chapter02.html` — 메인 원고 (2-1, 2-2-A, 2-2-B, 2-3, 2-4절 포함)

### 코드 예제
- `code_examples/part2/chapter02_example1.sv` — BaseTransaction, BaseDriver, BaseMonitor + 테스트 모듈
- `code_examples/part2/chapter02_example2.sv` — RAMTransaction, RAMDriver (스캐폴딩 포함)
- `code_examples/part2/chapter02_example3.sv` — RAMMonitor + Scoreboard 3단계 (Step 1/2/3)
- `code_examples/part2/chapter02_example4.sv` — BaseTestcase, RAMBasicTestcase, RAMBurstTestcase + 다형성 데모
- `code_examples/part2/chapter02_example5_tb_top.sv` — TB 최상위 통합 모듈

### SVG 다이어그램
- `figures/part2/chapter02_fig1.svg` — RAM 검증 아키텍처 클래스 상속 구조 (800×520)
- `figures/part2/chapter02_fig2.svg` — 택배 시스템 비유 컴포넌트 역할 매핑 (800×440)
- `figures/part2/chapter02_fig3.svg` — 다형성 핸들 교체 다이어그램 (800×380)

---

## 기획 체크리스트 이행 확인

- [x] 2-2절 4개 클래스 2블록 분할 (2-2-A: Transaction+Driver, 2-2-B: Monitor+Scoreboard)
- [x] 2-2절 중간 10분 휴식 📌강사팁 (2-2-A 끝, 2-2-B 시작 전 배치)
- [x] Scoreboard 3단계 제시 (Step 1: 단순비교 → Step 2: 메모리모델 → Step 3: 에러카운팅+리포트)
- [x] 택배 비유 일관성 (주문서/배송기사/창고/CCTV/감사팀 — 표 + SVG 2개로 시각화)
- [x] Day 1 10분 복습 질문 (2-1 도입부 강사팁 박스에 3가지 질문 포함)
- [x] 다형성 체감 (Testcase 핸들 교체 — 코드 + SVG fig3 + FAQ + 면접 질문)
- [x] Day 3 연결고리 (2-4절에서 커버리지 개념 소개, 실습 구조 3단계 미리보기)
- [x] 모든 코드 스캐폴딩 포함 (`[빈칸]`, `/* YOUR CODE HERE */` 주석으로 표시)
- [x] 즉시 피드백 구조 (각 컴포넌트 완성 후 `$display` 출력 확인 — example1~4 모두 `initial` 테스트 블록 포함)

---

## 기술 노트 (리뷰어 참고)

### 코드 설계 결정

1. **`$cast` 사용 위치**: `RAMDriver.drive()`와 `RAMScoreboard.check()`에서 `BaseTransaction → RAMTransaction` 다운캐스팅에 사용. 실제 UVM 코드와 동일한 패턴이므로 실무 연결성 좋음.

2. **Scoreboard 3단계 상속**: `BaseScoreboard → RAMScoreboard_v2 → RAMScoreboard`로 점진적 상속. 의도적으로 3개 레이어로 나눠 "상속으로 확장하는 패턴"을 보여줌. 실무에서는 일반적으로 2레이어로 충분하나 교육 목적으로 3단계 채택.

3. **fork/join_none 패턴**: Monitor `run()` 백그라운드 실행. 교재에서 처음 나오는 동시성 패턴이므로 FAQ + `automatic` 키워드 설명 포함.

4. **템플릿 메서드 패턴**: `execute()` 메서드가 `virtual`이 아닌 이유를 자체점검에서 묻는 형태로 유도. 디자인 패턴 이름(Template Method Pattern)을 명시하여 Day 3 심화 연결.

5. **스캐폴딩 수준**:
   - 2-1절: 50% (BaseDriver 빈칸)
   - 2-2-A: 30% (주석으로 힌트 제공, 핵심 로직 포함)
   - 2-2-B: 20% (완성 코드 제공, 이해 확인 중심)
   - 2-3절: 50% (run() 프레임 제공, 고급 Burst는 완성)

### 알려진 제한 사항

- `foreach ({8'h00, 8'hFF}[i])` 구문: 일부 구버전 시뮬레이터에서 지원하지 않을 수 있음. `for` 루프로 대체 가능.
- `chapter02_example3.sv`의 `check()` 파라미터 호출 방식: Scoreboard에 쓰기 트랜잭션을 `sb.check(wr_tr, wr_tr)`로 전달하는 단순화 구현. 실제 UVM에서는 TLM 포트를 사용하나 교육 단계에서는 직접 호출 채택.
- 모든 예제는 `ram_if`와 `ram_dut`가 `chapter02_example1.sv`에 정의된 것에 의존. 컴파일 순서 준수 필요.

### 컴파일 명령 (Questa)
```bash
vlog code_examples/part2/chapter02_example1.sv \
     code_examples/part2/chapter02_example2.sv \
     code_examples/part2/chapter02_example3.sv \
     code_examples/part2/chapter02_example4.sv \
     code_examples/part2/chapter02_example5_tb_top.sv
vsim -c tb_top -do "run -all; quit"
```

---

## 리뷰 요청 포인트

1. **기술 정확성**: `$cast` 반환값 처리 방식, `automatic` 변수 동작, `fork/join_none` 패턴
2. **초보자 이해도**: Scoreboard 3단계가 너무 빠르게 진행되는지 여부
3. **스캐폴딩 수준**: 2-2-B가 20%로 낮은데 적절한지 (기획안 기준 "거의 완성 코드")
4. **다형성 체감**: fig3 다이어그램과 코드 설명이 충분한지

---

**리뷰 준비 완료. 검토 후 review_logs/chapter02_tech_review.md 등으로 피드백 주세요.**
