# Chapter 02 기술 리뷰 — Round 2 (재검증)

**리뷰어**: 기술 리뷰어 (Haiku)
**리뷰일**: 2026-03-18
**대상**: 수정된 `chapter02.html`, `chapter02_example3.sv`, `chapter02_example4.sv`

---

## C1. virtual interface → Day 3 연결고리

### 검증 결과: ✅ 해결됨

**HTML 2-2-B Monitor 구현부** (line 827-837):
- 새 팁 박스 "virtual interface가 Monitor를 가능하게 한다" 추가 확인.
- 설명 정확: "클래스는 소프트웨어 객체이지만 Monitor는 하드웨어 신호를 읽어야 한다 → virtual interface가 연결" — IEEE 1800 의미와 일치.
- "CCTV가 카메라 없이 존재하는 것" 비유 — 택배 시스템 비유와 일관성 유지.

**HTML 2-4절 Day 3 미리보기** (line 1369):
- "virtual interface 심화학습 — 여러 DUT에 동일한 검증 환경 재사용, dynamic interface 연결 패턴" 항목 추가 확인.
- Day 3 연결 적절: 2-2절에서 개념 도입 → Day 3에서 심화로 자연스러운 흐름.

**.sv 파일** (example3:52-54):
- `run()` 메서드 상단 주석에 virtual interface 언급 추가 확인.

**판정**: virtual interface 설명 기술적으로 정확, Day 3 연결 적절.

---

## M1. `automatic` 키워드 추가 정확성

### 검증 결과: ✅ 해결됨

**example3:55**: `virtual task automatic run()` — 정확.
- `task automatic`은 IEEE 1800-2012 Section 13.3.1에 따라 task 내 모든 변수를 automatic lifetime으로 선언.
- `forever` 루프 내 `BaseTransaction tr`가 매 iteration마다 새 공간 할당 — HTML 본문의 FAQ 설명과 일치.

**HTML line 868-869**: `virtual task automatic run()` 변경 확인.
- 주석 `// virtual task automatic: 루프 내 변수를 매 이터레이션마다 새로 할당` 추가 — 정확.

**주의점**: `task automatic`과 블록 내 `automatic` 키워드가 공존 (line 61). 이중 선언이지만 해가 없으며, 명시성 측면에서 오히려 교육적으로 좋음.

---

## M2. `foreach` 구문 변경의 기술적 동등성

### 검증 결과: ✅ 해결됨

**example3:264-273** (쓰기 3회):
- `foreach({8'hA0,...}[i])` → `automatic` 배열 선언 + `for (int i = 0; i < 3; i++)` 변경 확인.
- 배열 초기화 `'{8'hA0, 8'hB1, 8'hC2}` — 기능적 동등.
- 호환성 주석 (line 261-262) 추가 확인.

**example4:105-121** (경계값 테스트):
- `foreach({8'h00, 8'hFF}[i])` → `automatic` 배열 선언 + `for (int i = 0; i < 2; i++)` 변경 확인.
- 호환성 주석 (line 102-103) 추가 확인.
- 기능적 동등성 확인: 동일한 주소에 대해 동일한 쓰기/읽기/검증 수행.

**시뮬레이터 호환성**: Questa, VCS, Xcelium 모두 `for` + 배열 초기화 지원. 문제 없음.

---

## M3. `burst_len` assert 추가 적절성

### 검증 결과: ✅ 해결됨

**example4:150-153**:
```sv
assert (burst_len > 0)
  else $fatal(1, "[%s] burst_len=%0d 은 1 이상이어야 합니다!", test_name, burst_len);
assert (burst_len <= 256)
  else $fatal(1, "[%s] burst_len=%0d 은 256 이하이어야 합니다!", test_name, burst_len);
```

- 하한 검증 (> 0): `$urandom_range(0, 255 - burst_len)` 음수 방어 — 정확.
- 상한 검증 (<= 256): 메모리 범위(0-255) 초과 방어 — 정확.
- `$fatal` 메시지에 `test_name`, `burst_len` 포함 — 디버깅 용이.
- `assert` 구문은 Questa/VCS/Xcelium 모두 지원.

---

## 추가 확인: M4~M6

- **M4** (capture 스캐폴딩): example3:29-35에 힌트 4단계, line 38/41에 `[FILL IN]` 주석 확인. 적절.
- **M5** (Step 2→3 전환): HTML line 993-997에 팁 박스 "Step 2는 정확성 확인, Step 3은 통계" 확인. 실무 동기 포함. 적절.
- **M6** ($cast 설명): HTML line 764-776에 팁 박스 확인. `$cast(dest, src)` 동작, 반환값, 택배 비유 모두 기술적으로 정확.

---

## 종합 판정

| 항목 | 상태 |
|------|------|
| C1. virtual interface 설명 + Day 3 연결 | ✅ 해결 — 정확, 연결 적절 |
| M1. `automatic` 키워드 | ✅ 해결 — HTML/.sv 일치, 기술적 정확 |
| M2. `foreach` → `for` 변환 | ✅ 해결 — 기능적 동등, 호환성 향상 |
| M3. `burst_len` assert | ✅ 해결 — 범위 방어 적절 |
| M4~M6 추가 수정 | ✅ 확인 — 모두 적절 |

**Critical: 0 / Major: 0 / Minor: 0 (잔여)**

**최종 승인 가능합니다.**
