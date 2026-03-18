# Chapter 03 기술저자 수정 보고서 (Round 1)

**수정 완료 시각**: 2026-03-18
**수정자**: 기술저자

## 수정 내역

### [M-1] 커버리지 수치 통일

- **manuscripts/part3/chapter03.html L439**: `cp_burst : 25.0%` → `cp_burst : 45.0%`
  - 주석도 "단일 트랜잭션만 커버됨" → "burst 일부만 커버됨"으로 수정 (45%에 맞게)
- **figures/part3/chapter03_fig3.svg**: 이미 `45%`로 표시되어 있어 변경 불필요
  - L26: `<text>` 요소에 "45%" 확인 완료
- **학습 목표 (L411)**: 이미 "burst=45%"로 기재되어 있어 변경 불필요
- **결과**: HTML 본문, SVG, 학습 목표 모두 **45%로 통일** 완료

### [M-2] 시나리오 A 경합 조건 경고

- **manuscripts/part3/chapter03.html L289-294**: 시나리오 A 카드 내부에 경고 텍스트 추가
  - 경합 조건 발생 가능성 명시
  - "이를 발견하고 해결하는 것이 목표"로 학생 불안감 경감
  - 시각적으로 구분되는 스타일 (주황색 좌측 border + 배경)
- **code_examples/part3/chapter03_level2_frame.sv L193-205**: HINT A-1 상단에 경합 조건 경고 + fork...join_any 동기화 기법 예시 추가
  - `#1` delay를 통한 동기화 포인트 명시
  - "실무 검증팀의 표준"임을 언급

## 검증 항목

- [x] HTML과 SVG 모두 burst 커버리지 45%로 통일
- [x] 경고 텍스트는 학생 불안감 고려 (결함 발견이 "목표"임을 명시)
- [x] Hint 코드 예시는 실행 가능한 SystemVerilog (fork...join_any + #delay)
- [x] 모든 파일 저장 확인
