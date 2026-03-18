// ============================================================
// Chapter 3 Level 1 프레임 (스캐폴딩 90%)
// 파일: code_examples/part3/chapter03_level1_frame.sv
// 목적: Chapter 02 코드를 확장하여 기본 검증 완성
// 호환: Questa Sim / VCS / Vivado Simulator
// ============================================================
// 📌 사용 방법:
//   - [TODO] 표시된 5개 빈칸만 채우면 완성됩니다.
//   - 컴파일 전에 chapter02_example1~4.sv 먼저 컴파일하세요.
//   - 완성 후 tb_level1 모듈을 시뮬레이션하세요.
// ============================================================

// --------------------------------------------------
// Level 1 확장: RAMDriver에 burst_write() 메서드 추가
// Chapter 02의 RAMDriver를 상속합니다.
// --------------------------------------------------
class RAMDriver_L1 extends RAMDriver;

  function new(virtual ram_if _vif);
    super.new(_vif);
  endfunction

  // ============================================================
  // [TODO 1/5] burst_write() 메서드를 완성하세요.
  // 목적: start_addr부터 burst_len개 주소에 연속으로 데이터를 씁니다.
  // 힌트:
  //   - for 루프를 burst_len번 반복
  //   - 매 반복마다 RAMTransaction 생성 후 drive() 호출
  //   - 주소는 start_addr + i, 데이터는 data_arr[i]
  // ============================================================
  task burst_write(
    input int          burst_len,
    input logic [7:0]  start_addr,
    input logic [7:0]  data_arr[]   // 동적 배열
  );
    // [TODO 1] 여기를 구현하세요 --------------------------
    // 예시 시작:
    // for (int i = 0; i < burst_len; i++) begin
    //   automatic RAMTransaction tr = new(start_addr + i, data_arr[i], 1'b1);
    //   drive(tr);
    //   @(posedge vif.clk);
    // end
    // -----------------------------------------------------
    $display("[RAMDriver_L1] burst_write: 미구현 — TODO 1을 채우세요!");
  endtask

  // ============================================================
  // [TODO 2/5] burst_read() 메서드를 완성하세요.
  // 목적: start_addr부터 burst_len개 주소를 연속으로 읽습니다.
  // 힌트: burst_write와 거의 동일, we=0, data_arr에 rdata 저장
  // ============================================================
  task burst_read(
    input  int          burst_len,
    input  logic [7:0]  start_addr,
    output logic [7:0]  data_arr[]
  );
    data_arr = new[burst_len];
    // [TODO 2] 여기를 구현하세요 --------------------------
    $display("[RAMDriver_L1] burst_read: 미구현 — TODO 2를 채우세요!");
  endtask

endclass

// --------------------------------------------------
// Level 1 확장: RAMScoreboard에 burst_check() 추가
// --------------------------------------------------
class RAMScoreboard_L1 extends RAMScoreboard;

  // ============================================================
  // [TODO 3/5] burst_check() 메서드를 완성하세요.
  // 목적: burst 읽기 결과 배열을 한 번에 검증합니다.
  // 힌트:
  //   - for 루프로 burst_len만큼 반복
  //   - 각 addr에 대해 read_data[i] 와 mem_model[addr+i] 비교
  //   - 불일치 시 err_cnt++, 일치 시 pass_cnt++
  // ============================================================
  function void burst_check(
    input logic [7:0] start_addr,
    input logic [7:0] read_data[],
    input int         burst_len
  );
    // [TODO 3] 여기를 구현하세요 --------------------------
    $display("[SB_L1] burst_check: 미구현 — TODO 3을 채우세요!");
  endfunction

endclass

// --------------------------------------------------
// Level 1 확장: RAMBurstTestcase_L1
// Chapter 02의 RAMBurstTestcase를 상속하여 burst_write/read 검증 추가
// --------------------------------------------------
class RAMBurstTestcase_L1 extends BaseTestcase;
  RAMDriver_L1    drv_l1;
  RAMScoreboard_L1 sb_l1;
  RAMMonitor       mon;

  function new(RAMDriver_L1 _drv, RAMMonitor _mon, RAMScoreboard_L1 _sb);
    super.new("RAMBurstTestcase_L1");
    drv_l1 = _drv;
    mon    = _mon;
    sb_l1  = _sb;
    drv    = _drv;   // BaseTestcase.drv 에도 연결
    sb     = _sb;
  endfunction

  virtual task run();
    logic [7:0] write_data[];
    logic [7:0] read_data[];
    int blen = 8;

    $display("[L1] === Burst Write/Read 테스트 시작 ===");

    // ============================================================
    // [TODO 4/5] burst_write 후 burst_read를 호출하는 코드를 완성하세요.
    // 힌트:
    //   1. write_data = new[blen] 로 동적 배열 생성
    //   2. write_data[i] = $urandom_range(0, 255) 로 랜덤 데이터 채우기
    //   3. drv_l1.burst_write(blen, 8'h10, write_data) 호출
    //   4. sb_l1의 mem_model 갱신 (직접 대입 또는 write 트랜잭션 통보)
    //   5. drv_l1.burst_read(blen, 8'h10, read_data) 호출
    //   6. sb_l1.burst_check(8'h10, read_data, blen) 호출
    // ============================================================
    // [TODO 4] 여기를 구현하세요 --------------------------

    // -----------------------------------------------------
    $display("[L1] Burst 테스트 완료 — TODO 4를 채워야 동작합니다.");
  endtask

endclass

// --------------------------------------------------
// [TODO 5/5] tb_level1 모듈에서 올바른 순서로 실행하세요.
// 힌트: drv_l1.reset() → fork mon.run() → testcase.execute()
// --------------------------------------------------
module tb_level1;
  logic clk = 0;
  always #5 clk = ~clk;

  ram_if rif(.clk(clk));
  ram_dut dut(
    .clk(clk), .rst_n(rif.rst_n), .addr(rif.addr),
    .wdata(rif.wdata), .rdata(rif.rdata), .we(rif.we), .cs(rif.cs)
  );

  initial begin
    automatic RAMDriver_L1      drv = new(rif);
    automatic RAMMonitor        mon = new(rif);
    automatic RAMScoreboard_L1  sb  = new();
    automatic RAMBurstTestcase_L1 tc = new(drv, mon, sb);

    $display("=== Chapter 3 Level 1: Burst 검증 ===");
    $display("TODO 1~5를 완성하면 이 테스트가 동작합니다.");

    // [TODO 5] 여기를 구현하세요 --------------------------
    // fork mon.run(); join_none
    // tc.execute();
    // sb.report();
    // -----------------------------------------------------

    #100;
    $display("=== Level 1 완료! 자체점검으로 이동하세요. ===");
    $finish;
  end
endmodule
