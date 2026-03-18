# 기술 리뷰 — Chapter 01

## 종합 평가
- 기술 정확성: ⭐⭐⭐⭐ (4/5)
- 호환성: ⭐⭐⭐ (3/5)
- 코드 품질: ⭐⭐⭐⭐ (4/5)

## 발견 사항

### 🔴 Critical (2건)

**C1. `chapter01_example3.sv` — `ref` 파라미터의 시뮬레이터 호환성 문제**
- 위치: `Driver.drive()` (line 49-55), `Monitor.observe()` (line 86-91)
- 문제: `ref logic clk`을 task 인수로 사용. `ref`는 automatic context에서만 IEEE 1800-2017 표준에 부합하며, class method의 task는 기본적으로 automatic이므로 표준상 문제 없음. 그러나 **Vivado Simulator (xsim)는 task/function의 `ref` 인수를 제한적으로 지원**하며, 특히 `ref`로 module-level 신호를 전달할 때 컴파일 에러 또는 시뮬레이션 불일치가 발생할 수 있음.
- 영향: 헤더에 "Vivado / Questa / VCS" 호환이라 표기했으나, **Vivado xsim에서 컴파일 실패 가능성 높음**.
- 권고: (1) `ref` 대신 virtual interface 패턴 사용 권장, 또는 (2) example3의 호환성 표기에서 Vivado를 제외하고 "Questa / VCS" 또는 "Questa / VCS / Xcelium"으로 변경. (3) 교재 본문에 "`ref`는 일부 시뮬레이터에서 제한될 수 있다"는 주의 사항 추가.

**C2. `chapter01_example3.sv` — 읽기 검증 타이밍 오류**
- 위치: line 244-256 (테스트 시퀀스 2: 읽기)
- 문제: Driver가 읽기 트랜잭션을 drive한 후(posedge에서 we=0, addr=0x20 설정), 같은 posedge에서 RAM이 rdata를 래치함. 그 후 `@(posedge clk); @(negedge clk);`로 추가 대기하지만, Monitor의 `observe()`는 fork-join 내에서 이미 negedge에 샘플링함. 이때 rdata는 아직 이전 사이클 값일 수 있음.
- 구체적으로: RAM DUT는 `always_ff @(posedge clk)` 기반이므로 읽기 요청 후 **1 클락 뒤 posedge**에서 rdata가 갱신됨. line 251의 `@(posedge clk); @(negedge clk);`가 이를 보상하지만, Monitor가 fork 내에서 먼저 관찰한 값과 line 255의 `rdata`가 다른 시점의 값일 수 있음.
- 권고: 읽기 흐름의 타이밍 다이어그램을 명확히 하고, Monitor가 읽기 응답을 올바른 사이클에서 캡처하도록 수정 필요.

### 🟡 Major (2건)

**M1. `chapter01_example3.sv` — Transaction 캡슐화 일관성**
- 위치: line 12-29 (Transaction 클래스)
- 문제: example2에서는 `local` 키워드로 캡슐화를 강조했으나, example3에서는 Transaction 프로퍼티가 **public**으로 선언됨 (addr, data, is_write). Driver/Monitor가 `txn.addr`, `txn.is_write` 등을 직접 접근. 교육적으로 1-2절 캡슐화 교훈과 모순됨.
- 권고: 의도적 단순화라면 주석으로 "이 예제에서는 단순화를 위해 public 사용, 실무에서는 local+getter 권장"을 명시. 또는 getter 사용으로 통일.

**M2. `chapter01_example3.sv` — `observed_txns[$]`의 `$` 인덱스 혼동 가능성**
- 위치: line 110
- 문제: `observed_txns[$]`에서 `$`는 동적 배열/큐에서 마지막 인덱스를 의미하나, 초보자에게는 이 문법이 설명 없이 사용됨. 교재 본문에서도 `$`의 의미를 설명하지 않음.
- 권고: 코드 주석에 `$`가 "마지막 인덱스"임을 명시하거나, 본문에서 간략히 설명 추가.

### 🟢 Minor (3건)

**m1. `chapter01_example1.sv` — `ram_if` interface 미사용**
- 위치: line 9-20
- 문제: `ram_if` interface를 정의했으나 testbench에서 사용하지 않고 직접 signal을 연결. 교육 목적상 의도적이라면 주석으로 "이 예제에서는 interface를 사용하지 않음"을 명시하면 좋음.

**m2. HTML 본문 — 오타**
- 위치: `chapter01.html` line 336
- 내용: "스스로" → "스스로" (정확히는 "스스로"가 아닌 "스스로" 표기됨; 올바른 표기는 "스스로")

**m3. `chapter01_example4.sv` — Xcelium 호환성 미표기**
- 위치: 파일 헤더 및 HTML 본문
- 문제: 호환 도구에 Xcelium이 빠져 있음. example4는 기본 class/extends만 사용하므로 Xcelium에서도 문제 없이 동작함.

## 특정 항목 검토

### ref 파라미터 호환성 (기술 저자 요청)

`chapter01_example3.sv`의 `Driver.drive()`와 `Monitor.observe()` task에서 `ref logic clk`, `ref logic we` 등을 사용.

| 시뮬레이터 | ref 지원 | 비고 |
|------------|---------|------|
| **Questa/ModelSim** | O | class method의 ref 완전 지원 |
| **VCS** | O | automatic context에서 ref 정상 동작 |
| **Xcelium** | O | IEEE 1800-2017 준수 |
| **Vivado xsim** | **△** | ref 인수 지원이 제한적. module-level static 변수를 ref로 전달 시 에러 발생 가능. 특히 `ref logic clk`처럼 module scope의 신호를 class task에 ref로 넘기는 패턴은 xsim에서 "cannot pass variable to ref port" 류 에러 보고 사례 있음 |

**결론**: Questa/VCS/Xcelium에서는 문제 없음. **Vivado xsim 호환을 주장하려면 `ref` 대신 virtual interface 또는 hierarchical reference 패턴으로 변경 필요**. 현 상태에서는 example3 호환성 표기에서 Vivado를 제외하는 것이 정확함.

## 최종 권고

1. **[필수]** example3의 호환성 표기를 "Questa / VCS"로 수정하거나, `ref`를 제거하고 virtual interface 도입
2. **[필수]** 읽기 검증 타이밍 재확인 — Monitor 샘플링 시점과 Scoreboard 검증 시점의 rdata 값 일치 보장
3. **[권장]** example3 Transaction의 캡슐화 불일치에 대한 주석 보완
4. **[권장]** `$` 인덱스 문법 설명 추가
