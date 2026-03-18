# SystemVerilog OOP 3일 특강 교재

**목표**: SystemVerilog의 객체지향 프로그래밍을 이해하고, RAM 검증에 OOP를 활용하는 능력 배양

## 프로젝트 정보

| 항목 | 내용 |
|------|------|
| **교재명** | SystemVerilog Object-Oriented Programming for Verification |
| **대상** | 전공생 (Verilog/SystemVerilog 경험 보유) |
| **일정** | 3일 × 4시간 (총 12시간) |
| **대상 회로** | RAM (Read/Write) |
| **핵심 주제** | OOP 필요성, OOP 검증 패턴, RAM 검증 설계 |
| **비율** | 이론 30%, 실습 70% |

## 학습 목표

### Day 1: OOP 왜 필요한가?
- [ ] 절차형 Verilog testbench의 한계를 이해한다
- [ ] OOP의 핵심 개념 (클래스, 상속, 다형성)을 설명한다
- [ ] RAM 검증에서 OOP의 이점을 설명한다

### Day 2: SystemVerilog OOP로 RAM 검증 설계하기
- [ ] RAM 검증 아키텍처를 설계한다
- [ ] Driver, Monitor, Scoreboard 클래스를 구현한다
- [ ] 기본/고급 테스트케이스를 작성한다

### Day 3: 실습 & 심화
- [ ] 완전한 RAM 검증 환경을 구축한다 (Level 1, 2, 3)
- [ ] OOP 설계 패턴을 적용한다
- [ ] 커버리지를 분석하고 개선한다

## 디렉토리 구조

```
RAM_SV_OOP_Textbook/
├── README.md                          # 프로젝트 안내
├── CLAUDE.md                          # Claude Code 지침
├── TABLE_OF_CONTENTS.md               # 최종 확정 목차
├── .claude/settings.json              # Agent Teams 설정
│
├── agents/                            # 에이전트 정의 (7명)
│   ├── editor_in_chief.md
│   ├── technical_author.md
│   ├── technical_reviewer.md
│   ├── beginner_reader.md
│   ├── instructional_designer.md
│   ├── educational_psychologist.md
│   └── expert_instructor.md
│
├── templates/                         # HTML 템플릿 + CSS
│   ├── chapter_template.html
│   └── book_style.css
│
├── workflows/                         # 워크플로우 정의
│   ├── agent_team_workflow.md
│   ├── chapter_writing.md
│   ├── review_meeting.md
│   └── quality_checklist.md
│
├── manuscripts/                       # 원고 (HTML)
│   ├── part1/
│   │   ├── chapter01.html
│   │   ├── chapter02.html
│   │   ├── chapter03.html
│   │   └── chapter04.html
│   ├── part2/
│   │   ├── chapter05.html
│   │   ├── chapter06.html
│   │   └── chapter07.html
│   └── part3/
│       ├── chapter08.html
│       ├── chapter09.html
│       └── chapter10.html
│
├── code_examples/                     # 코드 예제
│   ├── part1/
│   ├── part2/
│   └── part3/
│
├── figures/                           # SVG 다이어그램
│   ├── part1/
│   ├── part2/
│   └── part3/
│
├── review_logs/                       # 리뷰 기록 (에이전트 생성)
│   └── (자동 생성됨)
│
└── output/                            # 최종 산출물
    ├── ppt/                           # 강의 PPT
    ├── workbook/                      # 워크북
    └── docx/                          # 교재 Word
```

## 집필 워크플로우

### Phase 1: 기획 회의 (3 에이전트 병렬)
- **참석**: 교육 설계자, 초보자 독자, 강사
- **산출물**: `chapterNN_plan.md`

### Phase 2: 초안 작성 (기술 저자 단독)
- **역할**: 원고 집필
- **산출물**: `chapterNN.html`, SVG, 코드 예제

### Phase 3: 병렬 리뷰 (4 에이전트 동시)
- **리뷰자**: 기술 리뷰어, 초보자 독자, 교육 설계자, 심리전문가, 강사
- **산출물**: 각 리뷰 로그 파일

### Phase 4: 종합 회의 + 수정 + 승인
- **편집장**: 피드백 조율, 최종 승인
- **기술 저자**: 피드백 반영 수정
- **산출물**: 최종 원고 + 회의록

## 에이전트 팀 (7명)

| 에이전트 | 역할 | 모델 |
|---------|------|------|
| 📋 **총괄 편집장** | 프로젝트 조율, 최종 승인 | Haiku |
| ✍️ **기술 저자** | 원고 집필, 코드, SVG 작성 | Sonnet |
| 🔍 **기술 리뷰어** | 코드 정확성, 기술 정확성 검증 | Haiku |
| 🎓 **초보자 독자** | 이해도 평가 | Haiku |
| 📐 **교육 설계자** | 학습 목표, 블룸 분류 검증 | Haiku |
| 🧠 **심리전문가** | 학습 불안, 동기 관리 | Haiku |
| 🎤 **전문 강사** | 강의 적합성, 비유 검증 | Haiku |

## 핵심 규칙

1. **원고는 HTML**, 다이어그램은 **SVG만** (ASCII art 금지)
2. **병렬 리뷰 필수** — 독립적 리뷰는 동시 실행
3. **각 절 2000~4000자**, 새 개념 시 **비유 필수**
4. **파일 충돌 방지**: 기술 저자만 HTML 수정, 리뷰어는 `review_logs/`만 작성
5. **용어 첫 등장 시 한글 설명**, 전문 용어만 나열 금지
6. **감정 곡선**: 호기심 → 약간의 불안 → 이해 → 성취감

## 최종 승인 기준

- ✅ 기술적 오류 0개, 주요 오류 0개
- ✅ 초보자 이해도 ⭐⭐⭐ 이상
- ✅ 교육 설계/심리적 안전성/강의 적합도 각 ⭐⭐⭐ 이상
- ✅ 완전 실행 가능한 코드

## 토큰 절약 전략

- **모델 혼합**: 기술 저자 = Sonnet, 나머지 = Haiku
- **요약 핸드오프**: Phase 간 전달은 `review_logs/` 요약 파일만
- **응답 압축**: 에이전트 출력 ≤ 500 토큰
- **컨텍스트 80%** 도달 시 즉시 `/compact` 실행

## 시작하기

### 1. 프로젝트 확인
```bash
cd RAM_SV_OOP_Textbook
ls -la
```

### 2. 에이전트 팀 생성 (자동 생성 예정)
- Team Lead: 총괄 편집장
- 7명 Teammate: 에이전트 정의 파일 기반

### 3. 첫 장(Chapter 01) 집필 시작
- Phase 1: 기획 회의
- Phase 2: 초안 작성
- Phase 3: 병렬 리뷰
- Phase 4: 수정 & 승인

## 문의 및 수정

- 목차 변경: `TABLE_OF_CONTENTS.md` 수정
- 에이전트 역할 변경: `agents/*.md` 수정
- 워크플로우 변경: `workflows/*.md` 수정

---

**프로젝트 시작일**: 2026-03-18
**예상 완료일**: TBD
