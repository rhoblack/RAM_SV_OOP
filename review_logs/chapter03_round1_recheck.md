# Chapter 03 Round 1 재검증 결과

**점검 시각**: 2026-03-18
**검증자**: 기술 리뷰어

## 검증 항목

### [M-1] 커버리지 수치 통일

- HTML L442 cp_burst: ✅ `45.0%` 확인
- HTML 주석: ✅ `"burst 일부만 커버됨 ← 주요 갭"` — 문맥에 적합
- SVG fig3 L26: ✅ burst 바 `45%` 표시, 갭 `55%` 표시, 질문 텍스트 `"burst=45%인 이유?"` 포함
- 학습 목표 L414: ✅ `"burst=45%인 원인을 코드 흐름으로 설명할 수 있다"` 기재
- **결론**: ✅ 3곳(HTML 리포트, SVG, 학습목표) 모두 45%로 통일 완료

### [M-2] 시나리오 A 경합 조건 경고

**HTML 검증** (L293-295):
- 경고 박스: ✅ 주황색 스타일 (`background:#fff3e0; border-left:3px solid #e65100; color:#bf360c`)
- 경고 텍스트: ✅ `"fork signal 간 timing 차이로 Scoreboard에서 transaction order 불일치 오류가 발생할 수 있습니다"` 포함
- 목표 안심 문장: ✅ `"이를 발견하고 해결하는 것이 이 시나리오의 목표입니다"` 포함

**SV 파일 검증** (`chapter03_level2_frame.sv` L193-208):
- HINT A-1 경고: ✅ `"⚠️ 시나리오 A: signal 경합 조건에 주의하세요!"` 포함
- 경고 설명: ✅ `"fork 내부에서 read/write가 동시에 발생하면 signal timing 차이로 Scoreboard에서 transaction order 불일치 오류가 발생"` 명시
- 동기화 기법: ✅ `fork...join_any` 코드 예시 제공 (L199-207)
- 동기화 포인트: ✅ `#1;  // 동기화 포인트 — write 완료 후 최소 지연` (L202)
- 실무 참조: ✅ `"이 기법은 실무 검증팀의 표준입니다"` (L208)

- **결론**: ✅ HTML 경고 박스 + SV HINT 모두 완비. 학생이 Scoreboard 오류를 사전에 예상하고, 해결 방향(fork...join_any + #1 delay)을 파악할 수 있음.

## 최종 판정

| 이슈 | 판정 | 비고 |
|------|------|------|
| M-1 커버리지 수치 통일 | ✅ **PASS** | 3곳 모두 45% 통일 |
| M-2 시나리오 A 경합 조건 경고 | ✅ **PASS** | 경고 + 코드 예시 완성 |

**Round 1 재검증**: ✅ **완료 — Round 2 진행 가능**
