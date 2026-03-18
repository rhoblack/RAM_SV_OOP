# Chapter 01 저자 핸드오프 노트

**작성자**: 기술 저자 (Sonnet)
**작성일**: 2026-03-18
**상태**: 초안 완성 → 리뷰 요청

---

## 산출물 목록

| 파일 | 설명 | 상태 |
|------|------|------|
| `manuscripts/part1/chapter01.html` | 1-1~1-4절 전체 원고 | 완성 |
| `code_examples/part1/chapter01_example1.sv` | 절차형 RAM testbench (1-1절) | 완성 |
| `code_examples/part1/chapter01_example2.sv` | Transaction 클래스 (1-2절) | 완성 |
| `code_examples/part1/chapter01_example3.sv` | Driver/Monitor/Scoreboard (1-3절) | 완성 |
| `code_examples/part1/chapter01_example4.sv` | Day 2 예고 뼈대 (1-4절) | 완성 |
| `figures/part1/chapter01_fig1.svg` | OOP 아키텍처 다이어그램 | 완성 |
| `figures/part1/chapter01_fig2.svg` | Day 1 학습 경로 시각화 | 완성 |

---

## 기획 대비 달성 여부

### 1-1절 (1시간)
- [x] 절차형 RAM testbench 한계 설명 (코드 중복, 재사용 불가, 유지보수 어려움)
- [x] 프레이밍: "확장 필요성" (한계 X → 출발점 O)
- [x] 실습: 기본 RAM 읽기/쓰기 testbench (`chapter01_example1.sv`)
- [x] 비유: "일회용 시험지" 포함
- [x] 💡팁: "절차형 경험이 OOP 학습의 좋은 출발점" 포함
- [x] 🔍자체점검: 2문항 포함

### 1-2절 (1시간)
- [x] 클래스 + 객체 + 캡슐화 (상속/다형성은 1-3으로)
- [x] 비유: 클래스=설계도, 객체=제품, 캡슐화=자판기 내부 회로
- [x] Transaction 클래스 예제 (스캐폴딩 포함, `chapter01_example2.sv`)
- [x] 용어: class, object, encapsulation, handle, new()/생성자 모두 정의
- [x] ❓FAQ: "OOP 처음 배울 때 혼란스러운 것은 정상" 포함
- [x] 📌강사팁: "캡슐화까지 이해했으면 충분" 포함
- [x] 🔍자체점검: 3문항 포함

### 1-3절 (1.5시간)
- [x] 학습 목표: "구분한다/분석한다" (Analyze 수준)
- [x] 상속 + 다형성 도입 (1-2에서 연기된 개념)
- [x] Driver/Monitor/Scoreboard 분리 설명
- [x] 비유: Driver=시험감독관, Monitor=채점관, Scoreboard=정답지 비교표
- [x] 브릿지 활동: "절차형 코드의 어느 부분이 어느 컴포넌트인가?" 질문 포함
- [x] 아키텍처 다이어그램 SVG (`chapter01_fig1.svg`)
- [x] 💡팁: "아키텍처 전체 외울 필요 없음" 포함
- [x] 🔍자체점검: 3문항 포함
- [x] 🎯면접 포인트: Driver vs Monitor 질문/답변

### 1-4절 (0.5시간)
- [x] Day 1 핵심 3가지 표로 정리
- [x] "내일 작성할 Driver 뼈대" 코드 스니펫 (`chapter01_example4.sv`)
- [x] SVG 다이어그램: 4시간 학습 경로 (`chapter01_fig2.svg`)
- [x] 🔍자체점검: 3문항 + "2개 이상 맞으면 Day 2 준비 완료" 문구

### Aside 박스 5종 완성 여부
- [x] 💡팁: 3개 포함 (1-1, 1-3, 1-4)
- [x] ❓FAQ: 1개 포함 (1-2)
- [x] 🎯면접: 1개 포함 (1-3)
- [x] 📌강사팁: 1개 포함 (1-2)
- [x] 🔍자체점검: 4개 포함 (각 절마다)

---

## 기술적 주의사항 (리뷰어에게)

### 코드 관련
1. **chapter01_example3.sv**: `Driver`, `Monitor` 클래스의 `task drive()` / `task observe()`에서
   `ref` 파라미터로 신호를 전달하는 방식을 사용했습니다.
   실제 UVM에서는 virtual interface를 사용하지만, Day 1 수준에서는 단순화를 위해 ref 방식을 채택했습니다.
   이 선택이 적절한지 기술 리뷰어 검토 요청합니다.

2. **chapter01_example3.sv**: `class Driver` 정의 내 `virtual interface는 Day 2에서 학습합니다.`
   라인이 주석 없이 작성된 버그를 집필 직후 수정 완료했습니다 (`//` 추가). ← **수정 완료**

3. **캡슐화 예제**: `local` 키워드 사용 예제가 실제 컴파일 가능한지 시뮬레이터 검증 요청합니다.

### 교육 설계 관련
- 1-3절 분량이 다소 많을 수 있습니다 (1.5시간 분량 → HTML 내용이 1-1, 1-2보다 많음).
  강사 재량으로 브릿지 활동을 숙제로 전환할 수 있습니다.

---

## 알려진 이슈

| 우선순위 | 이슈 | 위치 |
|---------|------|------|
| ~~🔴 Critical~~ | ~~`chapter01_example3.sv`의 Driver 클래스 내 주석 없는 한국어 문장~~ → **수정 완료** | example3.sv:60행 |
| 🟡 Major | Day 2 예고 코드(example4.sv)에 `TODO` 주석이 있어 미완성처럼 보일 수 있음 | example4.sv 전체 |
| 🟢 Minor | 비교 테이블의 절차형/OOP 컬럼 색상 통일 필요 | chapter01.html CSS |
