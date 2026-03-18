// ============================================================
// Chapter 3 Level 2 프레임 (스캐폴딩 50%)
// 파일: code_examples/part3/chapter03_level2_frame.sv
// 목적: 고급 검증 시나리오 3가지 중 선택 구현
// 호환: Questa Sim / VCS / Vivado Simulator
// ============================================================
// 📌 사용 방법:
//   아래 3가지 시나리오 중 1개 이상을 선택하여 구현하세요.
//   시그니처만 제공됩니다 — 구현은 자유입니다.
//   막히면 파일 하단의 [HINT] 블록을 펼쳐보세요.
// ============================================================

// ============================================================
// [선택지 A] 동시 Read/Write (fork 병렬)
// ============================================================
class ConcurrentTestcase extends BaseTestcase;
  RAMMonitor    mon;
  int           num_concurrent = 4;

  function new(RAMDriver _drv, RAMMonitor _mon, RAMScoreboard _sb);
    super.new("ConcurrentTestcase");
    drv = _drv;  mon = _mon;  sb = _sb;
  endfunction

  // 시그니처 제공 — 구현은 직접!
  virtual task run();
    // 목표: 여러 주소에 동시에(fork) 읽기/쓰기를 실행하고
    //       Scoreboard로 결과를 검증한다.
    //
    // 구현하세요 ↓
    $display("[ConcurrentTC] 미구현 — 직접 구현하세요!");
  endtask

endclass

// ============================================================
// [선택지 B] 메모리 보호 (특정 영역 쓰기 금지)
// ============================================================

// 보호 정책 클래스 — 구현 힌트만 제공
class MemProtectPolicy;
  // protected_start ~ protected_end 범위의 주소는 쓰기 금지
  logic [7:0] protected_start = 8'hF0;
  logic [7:0] protected_end   = 8'hFF;

  // is_write_allowed(): 해당 주소에 쓰기가 허용되는지 반환
  // true = 허용, false = 금지
  function bit is_write_allowed(logic [7:0] addr);
    // 구현하세요 ↓
    return 1'b1;  // 기본값: 모두 허용 (이를 수정하세요)
  endfunction
endclass

class ProtectedRAMDriver extends RAMDriver;
  MemProtectPolicy policy;

  function new(virtual ram_if _vif, MemProtectPolicy _policy);
    super.new(_vif);
    policy = _policy;
  endfunction

  // drive() 오버라이드: 보호 영역 쓰기 시도 시 경고 후 스킵
  virtual task drive(BaseTransaction tr);
    RAMTransaction ram_tr;
    if (!$cast(ram_tr, tr)) $fatal(1, "캐스팅 실패");

    if (ram_tr.we && !policy.is_write_allowed(ram_tr.addr)) begin
      $display("[ProtectedDriver] 보호 영역 쓰기 시도 차단: addr=%0h", ram_tr.addr);
      // 구현하세요: 차단 카운터 증가, 트랜잭션 스킵 등
      return;
    end
    super.drive(tr);   // 허용된 경우 부모 drive() 호출
  endtask

endclass

class MemProtectTestcase extends BaseTestcase;
  ProtectedRAMDriver pdrv;
  RAMMonitor         mon;

  function new(ProtectedRAMDriver _drv, RAMMonitor _mon, RAMScoreboard _sb);
    super.new("MemProtectTestcase");
    pdrv = _drv;  drv = _drv;  mon = _mon;  sb = _sb;
  endfunction

  virtual task run();
    // 목표: 보호 영역(0xF0~0xFF)에 쓰기 시도 → 차단 확인
    //       일반 영역(0x00~0xEF)은 정상 동작 확인
    //
    // 구현하세요 ↓
    $display("[MemProtectTC] 미구현 — 직접 구현하세요!");
  endtask

endclass

// ============================================================
// [선택지 C] 에러 주입 (wrong data 감지)
// ============================================================

// 에러 주입 드라이버: 일정 확률로 데이터를 변조
class FaultyRAMDriver extends RAMDriver;
  int fault_rate_pct;   // 오류 주입 비율 (0~100%)
  int fault_count;

  function new(virtual ram_if _vif, int fault_pct = 10);
    super.new(_vif);
    fault_rate_pct = fault_pct;
    fault_count    = 0;
  endfunction

  // drive() 오버라이드: fault_rate_pct% 확률로 데이터 반전
  virtual task drive(BaseTransaction tr);
    RAMTransaction ram_tr;
    if (!$cast(ram_tr, tr)) $fatal(1, "캐스팅 실패");

    if (ram_tr.we) begin
      // 구현하세요: $urandom_range(0,99) < fault_rate_pct 이면
      //            ram_tr.data를 반전 또는 0xFF로 변조
    end
    super.drive(tr);
  endtask

endclass

class ErrorInjectionTestcase extends BaseTestcase;
  FaultyRAMDriver fdrv;
  RAMMonitor      mon;

  function new(FaultyRAMDriver _drv, RAMMonitor _mon, RAMScoreboard _sb);
    super.new("ErrorInjectionTestcase");
    fdrv = _drv;  drv = _drv;  mon = _mon;  sb = _sb;
  endfunction

  virtual task run();
    // 목표: 오류 주입 드라이버로 쓰기 → 읽기 → Scoreboard가 오류 감지
    //       fdrv.fault_count를 출력하여 실제 주입된 오류 수 확인
    //
    // 구현하세요 ↓
    $display("[ErrorInjTC] 미구현 — 직접 구현하세요!");
  endtask

endclass

// --------------------------------------------------
// TB: 선택한 시나리오를 실행하세요.
// --------------------------------------------------
module tb_level2;
  logic clk = 0;
  always #5 clk = ~clk;

  ram_if rif(.clk(clk));
  ram_dut dut(
    .clk(clk), .rst_n(rif.rst_n), .addr(rif.addr),
    .wdata(rif.wdata), .rdata(rif.rdata), .we(rif.we), .cs(rif.cs)
  );

  initial begin
    automatic RAMMonitor    mon = new(rif);
    automatic RAMScoreboard sb  = new();
    automatic BaseTestcase  tc;

    $display("=== Chapter 3 Level 2: 고급 검증 ===");
    $display("구현할 시나리오를 선택하세요: A(동시), B(보호), C(에러주입)");

    fork mon.run(); join_none

    // 선택한 시나리오의 주석을 해제하세요:

    // --- 시나리오 A ---
    // automatic RAMDriver drv_a = new(rif);
    // tc = new ConcurrentTestcase(drv_a, mon, sb);

    // --- 시나리오 B ---
    // automatic MemProtectPolicy policy = new();
    // automatic ProtectedRAMDriver drv_b = new(rif, policy);
    // tc = new MemProtectTestcase(drv_b, mon, sb);

    // --- 시나리오 C ---
    // automatic FaultyRAMDriver drv_c = new(rif, 20); // 20% 오류율
    // tc = new ErrorInjectionTestcase(drv_c, mon, sb);

    if (tc != null) tc.execute();
    else $display("시나리오를 선택하세요 (위 주석 해제)");

    $finish;
  end
endmodule

// ============================================================
// ★★★ HINT BLOCK — 실무 표준 기법 ★★★
// ============================================================
// 아래 3가지 접근법은 검증팀이 매일 사용하는 실무 표준 기법입니다.
// 선택하여 적용하세요.
// 힌트를 참고하는 것은 팀과 함께 설계하는 실무의 협력 방식을 배우는 것입니다.
// 완벽한 혼자만의 풀이보다, 협력 중심 설계가 훨씬 더 전문적입니다.
// ============================================================

// ------ [HINT A-1] 기본 구조만 ------
// ⚠️ 시나리오 A: signal 경합 조건에 주의하세요!
//    fork 내부에서 read/write가 동시에 발생하면 signal timing 차이로
//    Scoreboard에서 transaction order 불일치 오류가 발생할 수 있습니다.
//    이를 방지하려면 fork...join_any 동기화 기법을 사용하세요:
//
//    fork
//      begin
//        wr_transaction();
//        #1;  // 동기화 포인트 — write 완료 후 최소 지연
//      end
//      begin
//        rd_transaction();
//      end
//    join_any
//    이 기법은 실무 검증팀의 표준입니다.
//
// task run();
//   fork
//     begin  // 스레드 1: 쓰기
//       for (int i=0; i<4; i++) begin
//         automatic RAMTransaction wr = new(8'h00+i, $urandom, 1'b1);
//         drv.drive(wr);
//       end
//     end
//     begin  // 스레드 2: 읽기 (다른 주소)
//       for (int i=0; i<4; i++) begin
//         automatic RAMTransaction rd = new(8'h10+i, 8'h00, 1'b0);
//         drv.drive(rd);
//       end
//     end
//   join
// endtask

// ------ [HINT A-2] 타이밍 명시 ------
// 쓰기: clk 0,2,4,6 사이클
// 읽기: clk 1,3,5,7 사이클 (엇갈리게)
// @(posedge clk) 사이에 drive 호출 위치를 조정하세요.

// ------ [HINT A-3] 거의 완성 코드 ------
// virtual task run();
//   fork
//     begin
//       repeat(num_concurrent) begin
//         automatic RAMTransaction wr = new();
//         wr.randomize_tr(); wr.we = 1'b1; wr.addr[7:4] = 4'h0;
//         drv.drive(wr); sb.check(wr, wr);
//         repeat(2) @(posedge drv.vif.clk);
//       end
//     end
//     begin
//       @(posedge drv.vif.clk);  // 1클럭 오프셋
//       repeat(num_concurrent) begin
//         automatic RAMTransaction rd = new();
//         rd.randomize_tr(); rd.we = 1'b0; rd.addr[7:4] = 4'h1;
//         drv.drive(rd);
//         repeat(2) @(posedge drv.vif.clk);
//         if (mon.observed_q.size() > 0) begin
//           automatic BaseTransaction obs = mon.observed_q.pop_back();
//           sb.check(rd, obs);
//         end
//       end
//     end
//   join
// endtask

// ------ [HINT B-1] MemProtectPolicy.is_write_allowed() ------
// function bit is_write_allowed(logic [7:0] addr);
//   return !(addr >= protected_start && addr <= protected_end);
// endfunction

// ------ [HINT C-1] FaultyRAMDriver.drive() 오류 주입 ------
// if ($urandom_range(0, 99) < fault_rate_pct) begin
//   ram_tr.data = ~ram_tr.data;  // 데이터 반전
//   fault_count++;
//   $display("[Faulty] 오류 주입: addr=%0h", ram_tr.addr);
// end
