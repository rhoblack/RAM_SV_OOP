# Claude Code 프로젝트 지침 — SystemVerilog OOP 3일 특강 교재

## 프로젝트 개요

- **프로젝트명**: SystemVerilog OOP 3일 특강 교재
- **목표**: RAM 검증을 중심으로 SystemVerilog의 OOP 이해 및 활용 능력 배양
- **기간**: 3일 × 4시간 (총 12시간)
- **방식**: 이론 30%, 실습 70% (완전 실행 가능한 코드 포함)

## Claude Code 작업 방식

### 1. 절대 규칙 (DO NOT)

- ❌ **집필 전 명시 지시 금지**: 사용자가 "집필해"라고 하기 전에는 절대 교재 본문(HTML)을 작성하지 않기
- ❌ **파일 충돌**: 기술 저자가 아닌 다른 에이전트가 HTML 파일 수정 금지
- ❌ **ASCII art 사용**: 모든 다이어그램은 SVG로만 작성
- ❌ **과도한 설명**: Phase 간 핸드오프 시 요약 파일 경로만 전달 (전체 대화 히스토리 금지)

### 2. 작업 흐름

#### Phase 1: 기획 회의 (3 에이전트 병렬)
```
🎯 목표: 챕터 기획안 작성
👥 참석: 총괄 편집장, 교육 설계자, 초보자 독자, 전문 강사
📤 산출물: manuscripts/partN/chapterNN_plan.md
⏱️ 예상 시간: 에이전트가 판단
```

**체크리스트**:
- [ ] 학습 목표 정의 (블룸 분류 동사 포함)
- [ ] 난이도 평가
- [ ] 대상 독자 이해도 체크
- [ ] 강사 관점 피드백

#### Phase 2: 초안 작성 (기술 저자 단독)
```
🎯 목표: 완전한 원고 작성
👥 담당: 기술 저자
📤 산출물: manuscripts/partN/chapterNN.html + code_examples/ + figures/
⏱️ 예상 시간: 에이전트가 판단
```

**작성 원칙**:
- 각 절 2000~4000자
- 새 개념 시 비유/실생활 예시 필수
- 용어 첫 등장 시 한글 설명
- 5종 aside 박스 포함 (💡팁, ❓FAQ, 🎯면접, 📌강사팁, 🔍자체점검)
- 완전 실행 가능한 코드 예제

#### Phase 3: 병렬 리뷰 (4~5 에이전트 동시)
```
🎯 목표: 다각도 품질 검증
👥 리뷰자: 기술 리뷰어, 초보자 독자, 교육 설계자, 심리전문가, 강사
📤 산출물: review_logs/chapterNN_*.md (각 리뷰자별)
⏱️ 예상 시간: 에이전트가 병렬 실행
```

**리뷰 분류**:
- 🔴 **Critical**: 기술 오류, 이해 불가능, 심각한 심리적 불안
- 🟡 **Major**: 부분적 오류, 개선 필요
- 🟢 **Minor**: 스타일, 네이밍

#### Phase 4: 종합 회의 + 수정 + 승인
```
🎯 목표: 피드백 조율 및 최종 승인
👥 참석: 총괄 편집장, 기술 저자
📤 산출물: review_logs/chapterNN_meeting.md + 수정된 chapterNN.html
⏱️ 예상 시간: 에이전트가 판단
```

**편집장 책임**:
- 리뷰 충돌 해결 (우선순위: 정확성 > 심리적 안전 > 이해도 > 분량)
- Critical/Major 이슈 0 확인
- 최종 승인 결정

### 3. 파일 명명 규칙

```
manuscripts/
├── part1/
│   ├── chapter01.html          # 1-1절
│   ├── chapter02.html          # 1-2절
│   ├── chapter03.html          # 1-3절
│   └── chapter04.html          # 1-4절
├── part2/
│   ├── chapter05.html          # 2-1절
│   ├── chapter06.html          # 2-2절
│   └── chapter07.html          # 2-3절
└── part3/
    ├── chapter08.html          # 3-1-1절
    ├── chapter09.html          # 3-1-2절
    └── chapter10.html          # 3-2절

code_examples/
├── part1/
├── part2/
└── part3/

figures/
├── part1/
├── part2/
└── part3/

review_logs/
├── chapter01_plan.md
├── chapter01_author_handoff.md (저자가 작성)
├── chapter01_tech_review.md
├── chapter01_beginner_review.md
├── chapter01_edu_review.md
├── chapter01_psych_review.md
├── chapter01_instructor_review.md
└── chapter01_meeting.md
```

### 4. 에이전트 팀 구성

| # | 에이전트 | 모델 | 책임 | Phase |
|----|---------|------|------|-------|
| 1 | 📋 총괄 편집장 | Haiku | 조율·승인 | 1, 4 |
| 2 | ✍️ 기술 저자 | Sonnet | 집필·코드·SVG | 2, 4(수정) |
| 3 | 🔍 기술 리뷰어 | Haiku | 코드·기술 검증 | 3 |
| 4 | 🎓 초보자 독자 | Haiku | 이해도 평가 | 1, 3 |
| 5 | 📐 교육 설계자 | Haiku | 학습 목표·블룸 | 1, 3 |
| 6 | 🧠 심리전문가 | Haiku | 동기·불안 관리 | 1, 3 |
| 7 | 🎤 전문 강사 | Haiku | 강의 적합성·비유 | 1, 3 |

**토큰 절약**:
- 기술 저자만 Sonnet (복잡한 집필 작업)
- 나머지 모두 Haiku (체크리스트/판단 작업)
- 약 50% 토큰 절약 기대

### 5. 토큰 절약 규칙

1. **Phase 간 핸드오프**: `review_logs/` 요약 파일 경로만 전달
2. **응답 압축**: 에이전트 보고는 500토큰 이내
3. **파일 선택적 읽기**: 코드 블록만 검토 (전체 HTML 읽지 않기)
4. **Thinking 제한**: `MAX_THINKING_TOKENS=8000` (기본값 31,999에서 축소)
5. **컨텍스트 관리**: 80% 도달 시 즉시 `/compact` 실행

### 6. 최종 승인 기준

✅ **집필 완료 조건**:
- 기술적 오류 (Critical) 0개
- 주요 오류 (Major) 0개
- 초보자 이해도 ⭐⭐⭐ 이상
- 교육 설계·심리적 안전성·강의 적합도 각 ⭐⭐⭐ 이상
- 모든 코드 완전 실행 가능 (빌드 & 실행 검증)

## 사용자 협업 방식

### 명령어

| 명령 | 의미 | 예시 |
|------|------|------|
| **집필해** | 해당 챕터를 집필 시작 (Phase 1→4) | "Chapter 01 집필해" |
| **리뷰해** | 완성된 챕터 리뷰 회의 진행 | "Chapter 01 리뷰해" |
| **수정해** | 피드백 반영하여 수정 | "리뷰 피드백 수정해" |
| **승인해** | 최종 승인 | "최종 승인해" |
| **팀 정리** | 팀 및 모든 에이전트 종료 | "집필 완료, 팀 정리해" |

### 피드백 제공

```
리뷰 피드백:
- [Critical] 기술 오류: ...
- [Major] 이해도 부족: ...
- [Minor] 스타일: ...
```

## 컨텍스트 유지

### 메모리 (자동 저장)
- 사용자의 선호도, 역할, 지식 수준
- 프로젝트 진행 상황, 일정
- 이전 결정 사항, 피드백

### 현재 세션 상태
- 현재 Phase (1, 2, 3, 4)
- 작업 중인 챕터
- 에이전트 팀 상태

## 문제 해결

### 에이전트가 작업을 안 하는 경우
1. 에이전트 정의 파일 확인 (`agents/*.md`)
2. 작업 할당 (TaskUpdate로 owner 지정)
3. 메시지 전송 (SendMessage로 작업 지시)

### 파일 충돌 발생 시
- 리뷰자는 `review_logs/` 디렉토리만 수정
- HTML 파일은 기술 저자만 수정
- 충돌 시 편집장이 조율

### 컨텍스트 부족 시
- `/compact` 명령어 실행
- 요약 파일(`review_logs/`)만 유지

## 특수 지침

### HTML 템플릿
- `templates/chapter_template.html` 사용
- SystemVerilog 문법 하이라이트 클래스 포함
- Responsive 웹 디자인

### SVG 다이어그램
- `figures/partN/chapterNN_figM.svg`로 저장
- 한글 텍스트 포함 가능
- 크기: 최대 800×600px

### 코드 예제
- `code_examples/partN/chapterNN_exampleM.sv`
- 완전 실행 가능 (컴파일 & 시뮬레이션)
- 주석은 한글 사용 가능
- RAM 검증 모듈 import 필수

## 프로젝트 참조 파일

- **목차**: `TABLE_OF_CONTENTS.md`
- **에이전트 정의**: `skills/textbook-authoring/references/agents.md`
- **워크플로우**: `skills/textbook-authoring/references/workflows.md`
- **품질 체크**: `skills/textbook-authoring/references/quality.md`
- **토큰 절약**: `skills/textbook-authoring/references/token-strategy.md`

---

**작성일**: 2026-03-18
**마지막 수정**: 2026-03-18
