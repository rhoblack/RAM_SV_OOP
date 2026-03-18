// ============================================================
// Chapter 3 Level 3: 커버리지 수집 (코드 제공 — 분석 과제)
// 파일: code_examples/part3/chapter03_level3_coverage.sv
// 목적: covergroup/coverpoint 제공, 학생은 결과 읽기 + 갭 채우기
// 호환: Questa Sim / VCS
// ============================================================
// 📌 사용 방법:
//   이 파일의 코드를 수정하지 마세요.
//   시뮬레이션 후 커버리지 리포트를 분석하는 것이 과제입니다.
//   갭을 채울 테스트 추가는 chapter03_level3_gap_fill.sv에 작성하세요.
// ============================================================

// --------------------------------------------------
// RAMCoverGroup: 기능 커버리지 정의
// --------------------------------------------------
class RAMCoverGroup;
  // covergroup은 클래스 내부에 정의 가능
  // (시뮬레이터에 따라 외부 선언 필요할 수 있음)

  // 관찰할 신호를 저장하는 속성
  logic [7:0] sample_addr;
  logic [7:0] sample_data;
  logic       sample_we;
  int         sample_burst_len;

  // ---- covergroup 정의 ----
  covergroup ram_coverage;

    // CP1: 주소 커버리지 — 전체 범위를 4구간으로 분할
    cp_addr: coverpoint sample_addr {
      bins low_range    = {[8'h00 : 8'h3F]};  // 하위 25%
      bins mid_low      = {[8'h40 : 8'h7F]};  // 25~50%
      bins mid_high     = {[8'h80 : 8'hBF]};  // 50~75%
      bins high_range   = {[8'hC0 : 8'hFF]};  // 상위 25%
      bins boundary_low = {8'h00};             // 경계값 0x00
      bins boundary_hi  = {8'hFF};             // 경계값 0xFF
    }

    // CP2: 데이터 패턴 커버리지
    cp_data: coverpoint sample_data {
      bins all_zeros = {8'h00};           // 0x00
      bins all_ones  = {8'hFF};           // 0xFF
      bins alt_55    = {8'h55};           // 0101 패턴
      bins alt_AA    = {8'hAA};           // 1010 패턴
      bins random    = default;           // 나머지 랜덤 값
    }

    // CP3: 읽기/쓰기 커버리지
    cp_we: coverpoint sample_we {
      bins write_op = {1'b1};
      bins read_op  = {1'b0};
    }

    // CP4: Burst 길이 커버리지
    cp_burst: coverpoint sample_burst_len {
      bins single   = {1};           // 단일 트랜잭션
      bins short    = {[2:4]};       // 짧은 burst
      bins medium   = {[5:8]};       // 중간 burst
      bins long_b   = {[9:16]};      // 긴 burst
    }

    // Cross Coverage: 주소 범위 X 읽기/쓰기 조합
    cx_addr_we: cross cp_addr, cp_we;

  endgroup : ram_coverage

  // 생성자
  function new();
    ram_coverage = new();
  endfunction

  // 샘플링 메서드: 트랜잭션마다 호출
  function void sample(RAMTransaction tr);
    sample_addr      = tr.addr;
    sample_data      = tr.data;
    sample_we        = tr.we;
    sample_burst_len = tr.burst_len;
    ram_coverage.sample();   // 현재 값으로 커버리지 기록
  endfunction

  // 현재 커버리지 출력
  function void print_coverage();
    $display("================================================");
    $display("[Coverage] 기능 커버리지: %.1f%%",
             ram_coverage.get_coverage());
    $display("  cp_addr  : %.1f%%", ram_coverage.cp_addr.get_coverage());
    $display("  cp_data  : %.1f%%", ram_coverage.cp_data.get_coverage());
    $display("  cp_we    : %.1f%%", ram_coverage.cp_we.get_coverage());
    $display("  cp_burst : %.1f%%", ram_coverage.cp_burst.get_coverage());
    $display("  cx_addr_we: %.1f%%", ram_coverage.cx_addr_we.get_coverage());
    $display("================================================");
  endfunction
endclass

// --------------------------------------------------
// 커버리지 수집용 RAMMonitor 확장
// --------------------------------------------------
class RAMMonitor_Cov extends RAMMonitor;
  RAMCoverGroup cov;

  function new(virtual ram_if _vif, RAMCoverGroup _cov);
    super.new(_vif);
    cov = _cov;
  endfunction

  // capture() 오버라이드: 캡처 후 즉시 샘플링
  virtual function BaseTransaction capture();
    RAMTransaction tr;
    BaseTransaction base_tr = super.capture();
    if ($cast(tr, base_tr))
      cov.sample(tr);   // 커버리지 기록
    return base_tr;
  endfunction
endclass

// --------------------------------------------------
// Level 3 테스트 모듈
// 기본 테스트를 실행하고 커버리지 리포트 출력
// --------------------------------------------------
module tb_level3;
  logic clk = 0;
  always #5 clk = ~clk;

  ram_if rif(.clk(clk));
  ram_dut dut(
    .clk(clk), .rst_n(rif.rst_n), .addr(rif.addr),
    .wdata(rif.wdata), .rdata(rif.rdata), .we(rif.we), .cs(rif.cs)
  );

  initial begin
    automatic RAMCoverGroup     cov = new();
    automatic RAMDriver         drv = new(rif);
    automatic RAMMonitor_Cov    mon = new(rif, cov);
    automatic RAMScoreboard     sb  = new();
    automatic BaseTestcase      tc;

    $display("=== Chapter 3 Level 3: 커버리지 분석 ===");

    fork mon.run(); join_none

    // ---- 기본 테스트 실행 (이미 제공됨) ----
    // RAMBasicTestcase: 단순 read/write만 수행
    // → burst 커버리지가 낮을 것입니다.
    sb = new();
    tc = new RAMBasicTestcase(drv, mon, sb, 20);
    tc.execute();

    $display("\n--- 기본 테스트 후 커버리지 ---");
    cov.print_coverage();

    // ============================================================
    // [분석 과제 1] 위 커버리지 결과를 보고 질문에 답하세요:
    //   Q1. cp_burst의 'short', 'medium', 'long_b' bins가 0%인 이유는?
    //   Q2. cx_addr_we에서 어떤 조합이 부족한가?
    //   Q3. cp_data의 'alt_55', 'alt_AA'가 0%인 이유는?
    // ============================================================

    // ---- 갭 채우기 (TODO) ----
    // [분석 과제 2] 아래 주석을 해제하고 RAMBurstTestcase를 추가하세요.
    // sb = new();
    // tc = new RAMBurstTestcase(drv, mon, sb, 8, 5);
    // tc.execute();
    // cov.print_coverage();

    // [분석 과제 3] cp_data의 특수 패턴(0x00, 0xFF, 0x55, 0xAA)을
    // 의도적으로 테스트하는 코드를 작성하세요.
    // (3~5줄이면 충분합니다)

    // ---- 최종 커버리지 리포트 ----
    $display("\n--- 최종 커버리지 리포트 ---");
    cov.print_coverage();
    sb.report();

    $finish;
  end
endmodule
