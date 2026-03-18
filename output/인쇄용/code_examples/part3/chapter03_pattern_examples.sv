// ============================================================
// Chapter 3 설계 패턴 예제 (리팩토링 가이드)
// 파일: code_examples/part3/chapter03_pattern_examples.sv
// 목적: 학생이 이미 구현한 코드에 패턴명 붙여주기
// 호환: Questa Sim / VCS
// ============================================================

// ============================================================
// 패턴 1: Factory Pattern — Testcase 생성
// "여러분은 이미 이 패턴을 쓰고 있었습니다"
// ============================================================

// ---- Before (학생 코드 예시) ----
// initial begin
//   if (test_type == "basic") tc = new RAMBasicTestcase(...);
//   else if (test_type == "burst") tc = new RAMBurstTestcase(...);
//   else if (test_type == "protect") tc = new MemProtectTestcase(...);
// end
//
// → 새 테스트 추가마다 if-else 수정 필요 (Open/Closed 원칙 위반)

// ---- After: Factory Pattern ----
class TestcaseFactory;
  // 문자열 이름으로 Testcase 객체를 생성
  // → 생성 로직을 한 곳에 집중, TB 코드는 변경 불필요
  static function BaseTestcase create(
    string         test_name,
    RAMDriver      drv,
    RAMMonitor     mon,
    RAMScoreboard  sb
  );
    case (test_name)
      "basic":   return new RAMBasicTestcase(drv, mon, sb, 10);
      "burst":   return new RAMBurstTestcase(drv, mon, sb, 8, 5);
      default: begin
        $display("[Factory] 알 수 없는 테스트: %s", test_name);
        return null;
      end
    endcase
  endfunction
endclass

// ---- Factory 사용 예시 ----
// BaseTestcase tc = TestcaseFactory::create("burst", drv, mon, sb);
// tc.execute();
//
// 새 테스트 추가 시: Factory.create() 내 case에 한 줄만 추가!

// ============================================================
// 패턴 2: Observer Pattern — Monitor → Scoreboard 알림
// "여러분의 Monitor가 이미 Observer입니다"
// ============================================================

// ---- 학생 코드에서 이미 Observer 패턴을 사용하고 있음 ----
// Monitor(Subject)가 트랜잭션을 캡처 → Scoreboard(Observer)에 전달
//
// 더 명시적인 Observer 인터페이스:

// Subject 인터페이스 (알림 발송자)
class TransactionSubject;
  // Observer 목록
  // (SV에는 인터페이스 상속이 없으므로 콜백 함수 포인터나 큐로 구현)
  typedef function void callback_t(BaseTransaction tr);
  // 실무에서는 UVM의 uvm_analysis_port가 이 역할을 합니다.

  // 구독 등록 (간단화된 버전)
  // 실제 구현: mailbox, event, port 사용
  BaseTransaction pending_q[$];

  function void notify(BaseTransaction tr);
    pending_q.push_back(tr);
  endfunction
endclass

// ---- Observer Pattern 핵심 설명 ----
// Monitor.run() 에서 트랜잭션 캡처 후:
//   observed_q.push_back(tr)   ← 이것이 notify()
//
// Scoreboard에서:
//   obs = observed_q.pop_back()   ← 이것이 update()
//
// "여러분의 코드는 이미 느슨한 결합(loose coupling)의 Observer입니다!"

// ============================================================
// 패턴 3: Strategy Pattern — 검증 전략 교체
// "RAMBasicTestcase vs RAMBurstTestcase가 Strategy입니다"
// ============================================================

// ---- 학생 코드에서 이미 Strategy 패턴을 사용하고 있음 ----
// BaseTestcase tc;             ← Context (전략 보유자)
// tc = new RAMBasicTestcase()  ← ConcreteStrategy A
// tc = new RAMBurstTestcase()  ← ConcreteStrategy B
// tc.execute()                 ← 전략 실행

// ---- Strategy Pattern 리팩토링: 전략을 런타임에 교체 ----
class RAMVerificationEnv;
  // 모든 컴포넌트를 하나의 환경으로 묶기 (추가 리팩토링)
  RAMDriver     drv;
  RAMMonitor    mon;
  RAMScoreboard sb;
  BaseTestcase  strategy;   // ← 전략 핸들

  function new(virtual ram_if _vif);
    drv = new(_vif);
    mon = new(_vif);
    sb  = new();
  endfunction

  // 전략 교체: 런타임에 다른 테스트로 교체 가능
  function void set_strategy(BaseTestcase tc);
    strategy = tc;
  endfunction

  task run_all();
    if (strategy == null) begin
      $fatal(1, "[Env] 전략이 설정되지 않았습니다!");
    end
    fork mon.run(); join_none
    strategy.execute();
    sb.report();
  endtask
endclass

// ---- RAMVerificationEnv 사용 예시 ----
// initial begin
//   automatic RAMVerificationEnv env = new(rif);
//
//   // 전략 1: 기본 검증
//   env.set_strategy(new RAMBasicTestcase(env.drv, env.mon, env.sb, 10));
//   env.run_all();
//
//   // 전략 교체: Burst 검증으로 전환
//   env.sb = new();  // Scoreboard 리셋
//   env.set_strategy(new RAMBurstTestcase(env.drv, env.mon, env.sb, 8, 5));
//   env.run_all();
// end

// ============================================================
// 베스트 프랙티스 요약 (주석으로 제공)
// ============================================================
//
// BP-1: 클래스마다 단일 책임 (Single Responsibility)
//   - RAMDriver  : 드라이브만
//   - RAMMonitor : 관찰만
//   - RAMScoreboard : 검증만
//   → 한 클래스가 여러 책임을 지면 유지보수 비용 급증
//
// BP-2: 인터페이스(Base 클래스)로 소통 (Dependency Inversion)
//   - drive(BaseTransaction tr)  ← RAMTransaction이 아닌 BaseTransaction
//   - BaseTestcase tc            ← 구체 타입이 아닌 추상 타입
//   → 새 타입 추가 시 기존 코드 수정 불필요
//
// BP-3: $cast 실패를 항상 처리 (Defensive Coding)
//   if (!$cast(ram_tr, tr)) $fatal(1, "캐스팅 실패: 타입 확인 요망");
//   → 조용한 실패(null 핸들 접근)보다 즉시 오류 출력이 디버깅에 유리
//
// ============================================================
// UVM 전환 경로 (다음 단계)
// ============================================================
//
// Day 1~3에서 배운 것        →  UVM 대응
// ─────────────────────────────────────────
// BaseTransaction              →  uvm_sequence_item
// BaseDriver                   →  uvm_driver
// BaseMonitor                  →  uvm_monitor
// BaseScoreboard               →  uvm_scoreboard
// BaseTestcase                 →  uvm_test
// observed_q[$] (큐)          →  uvm_analysis_port (TLM)
// RAMVerificationEnv           →  uvm_env
// TestcaseFactory::create()    →  uvm_factory
//
// 핵심 메시지:
//   "UVM은 지금 만든 패턴을 표준화한 것입니다.
//    구조는 이미 알고 있습니다 — 문법만 배우면 됩니다."
