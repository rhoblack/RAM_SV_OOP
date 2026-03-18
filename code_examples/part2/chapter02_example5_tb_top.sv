// ============================================================
// Chapter 2 Example 5: TB 최상위 통합 (Top-level Testbench)
// 파일: code_examples/part2/chapter02_example5_tb_top.sv
// 목적: 2-1~2-3절의 모든 클래스를 통합한 완전한 검증 환경
// 호환: Questa Sim / VCS / Vivado Simulator
// ============================================================
// 컴파일 순서 (Questa 기준):
//   vlog chapter02_example1.sv chapter02_example2.sv \
//        chapter02_example3.sv chapter02_example4.sv \
//        chapter02_example5_tb_top.sv
//   vsim -c tb_top -do "run -all; quit"
// ============================================================

module tb_top;
  // ---- 클럭 생성 ----
  logic clk = 0;
  always #5 clk = ~clk;   // 10ns 주기 (100MHz)

  // ---- 인터페이스 및 DUT ----
  ram_if rif(.clk(clk));
  ram_dut dut (
    .clk   (clk),
    .rst_n (rif.rst_n),
    .addr  (rif.addr),
    .wdata (rif.wdata),
    .rdata (rif.rdata),
    .we    (rif.we),
    .cs    (rif.cs)
  );

  // ---- 검증 컴포넌트 ----
  RAMDriver      drv;
  RAMMonitor     mon;
  RAMScoreboard  sb;

  // ---- 테스트케이스 핸들 (다형성!) ----
  BaseTestcase tc;

  initial begin
    // 컴포넌트 생성
    drv = new(rif);
    mon = new(rif);
    sb  = new();

    $display("");
    $display("##########################################################");
    $display("#   Chapter 2 — RAM 검증 환경 통합 테스트                 #");
    $display("#   RAMBasicTestcase + RAMBurstTestcase 순차 실행         #");
    $display("##########################################################");
    $display("");

    // Monitor 백그라운드 실행
    fork
      mon.run();
    join_none

    // ==========================================
    // 테스트 시퀀스 1: 기본 검증
    // ==========================================
    $display("[TB_TOP] 테스트 1: RAMBasicTestcase 시작");
    tc = new RAMBasicTestcase(drv, mon, sb, 8);
    tc.execute();

    // ==========================================
    // 테스트 시퀀스 2: Burst 검증 (핸들 교체)
    // ==========================================
    sb = new();   // 새 테스트를 위해 Scoreboard 리셋
    $display("[TB_TOP] 테스트 2: RAMBurstTestcase 시작 (핸들 교체)");
    tc = new RAMBurstTestcase(drv, mon, sb, 8, 4);
    tc.execute();

    // ==========================================
    // 최종 요약
    // ==========================================
    $display("");
    $display("##########################################################");
    $display("#   모든 테스트 완료                                       #");
    $display("#   Monitor 총 캡처: %0d회", mon.capture_count);
    $display("#   Driver 총 드라이브: %0d회", drv.drive_count);
    $display("##########################################################");
    $display("");

    $finish;
  end

  // ---- 시뮬레이션 타임아웃 (무한 루프 방지) ----
  initial begin
    #100000;   // 100us 타임아웃
    $display("[ERROR] 시뮬레이션 타임아웃!");
    $finish;
  end
endmodule
