// ============================================================
// Chapter 2 Example 4: BaseTestcase + RAMBasicTestcase + RAMBurstTestcase
// 파일: code_examples/part2/chapter02_example4.sv
// 목적: Testcase 상속 + 다형성(핸들 교체) 체감
// 호환: Questa Sim / VCS / Vivado Simulator
// ============================================================

// (chapter02_example1~3.sv 이후 컴파일)

// --------------------------------------------------
// BaseTestcase: 모든 테스트케이스의 추상 기반 클래스
// 비유: "표준 택배 배달 절차서" — 어떤 배달이든 공통 절차 보유
// --------------------------------------------------
class BaseTestcase;
  // ---- 검증 컴포넌트 핸들 ----
  RAMDriver     drv;    // 배송 기사
  RAMMonitor    mon;    // CCTV
  RAMScoreboard sb;     // 감사팀

  string test_name;     // 테스트 이름 (리포트용)

  // ---- 생성자 ----
  function new(string name = "BaseTestcase");
    test_name = name;
  endfunction

  // ---- setup(): 테스트 시작 전 초기화 ----
  // 서브클래스에서 확장 가능 (virtual)
  virtual task setup();
    $display("\n[%s] === 테스트 시작 ===", test_name);
    drv.reset();
  endtask

  // ---- run(): 핵심 테스트 시나리오 (서브클래스에서 반드시 구현) ----
  virtual task run();
    $fatal(1, "[%s] run() must be overridden!", test_name);
  endtask

  // ---- teardown(): 테스트 종료 후 정리 + 리포트 ----
  virtual task teardown();
    sb.report();
    $display("[%s] === 테스트 종료 ===\n", test_name);
  endtask

  // ---- execute(): setup → run → teardown 순서 보장 ----
  // 템플릿 메서드 패턴: 순서를 부모가 정의, 내용은 자식이 채움
  task execute();
    setup();
    run();
    teardown();
  endtask
endclass

// --------------------------------------------------
// RAMBasicTestcase: 기본 테스트케이스 (단일 read/write)
// 비유: "일반 택배" — 하나씩 차례대로 배달
// --------------------------------------------------
class RAMBasicTestcase extends BaseTestcase;
  int num_tests;   // 테스트 반복 횟수

  function new(RAMDriver _drv, RAMMonitor _mon, RAMScoreboard _sb,
               int n = 10);
    super.new("RAMBasicTestcase");
    drv       = _drv;
    mon       = _mon;
    sb        = _sb;
    num_tests = n;
  endfunction

  // ---- run() 오버라이드: 기본 read/write 테스트 ----
  virtual task run();
    RAMTransaction wr_tr, rd_tr;
    logic [7:0] expected_data;

    $display("[%s] 기본 테스트 %0d회 시작", test_name, num_tests);

    repeat(num_tests) begin
      // 1. 랜덤 쓰기 트랜잭션 생성
      wr_tr = new();
      wr_tr.randomize_tr();
      wr_tr.we = 1'b1;        // 반드시 쓰기
      expected_data = wr_tr.data;

      // 2. 쓰기 드라이브
      drv.drive(wr_tr);
      sb.check(wr_tr, wr_tr);    // 쓰기는 모델 업데이트
      repeat(2) @(posedge drv.vif.clk);

      // 3. 동일 주소 읽기
      rd_tr = new(wr_tr.addr, 8'h00, 1'b0);
      drv.drive(rd_tr);
      repeat(2) @(posedge drv.vif.clk);

      // 4. Monitor 캡처값으로 Scoreboard 검증
      if (mon.observed_q.size() > 0) begin
        automatic BaseTransaction obs = mon.observed_q.pop_back();
        sb.check(rd_tr, obs);
      end
    end

    // 5. 경계값 테스트 (주소 0x00, 0xFF)
    // 주의: foreach({...}[i]) 구문은 일부 구버전 시뮬레이터 미지원
    //       호환성을 위해 배열 변수를 먼저 선언 후 for 루프 사용
    $display("[%s] 경계값 테스트 (0x00, 0xFF)", test_name);
    begin
      automatic logic [7:0] baddr[2] = '{8'h00, 8'hFF};
      for (int i = 0; i < 2; i++) begin
        wr_tr = new(baddr[i], 8'hA5, 1'b1);
        drv.drive(wr_tr);
        sb.check(wr_tr, wr_tr);
        repeat(2) @(posedge drv.vif.clk);

        rd_tr = new(baddr[i], 8'h00, 1'b0);
        drv.drive(rd_tr);
        repeat(2) @(posedge drv.vif.clk);
        if (mon.observed_q.size() > 0) begin
          automatic BaseTransaction obs = mon.observed_q.pop_back();
          sb.check(rd_tr, obs);
        end
      end
    end
  endtask
endclass

// --------------------------------------------------
// RAMBurstTestcase: 고급 테스트케이스 (연속 접근)
// 비유: "대량 택배" — 여러 건을 한꺼번에 연속 처리
// --------------------------------------------------
class RAMBurstTestcase extends BaseTestcase;
  int burst_len;     // 연속 접근 길이
  int num_bursts;    // 반복 횟수

  function new(RAMDriver _drv, RAMMonitor _mon, RAMScoreboard _sb,
               int blen = 8, int num = 5);
    super.new("RAMBurstTestcase");
    drv        = _drv;
    mon        = _mon;
    sb         = _sb;
    burst_len  = blen;
    num_bursts = num;
  endfunction

  // ---- run() 오버라이드: Burst 테스트 ----
  virtual task run();
    RAMTransaction tr;
    logic [7:0] base_addr;
    logic [7:0] burst_data[256];  // 쓴 데이터 기억용

    // burst_len 유효성 검사: 0 이하면 즉시 오류
    assert (burst_len > 0)
      else $fatal(1, "[%s] burst_len=%0d 은 1 이상이어야 합니다!", test_name, burst_len);
    assert (burst_len <= 256)
      else $fatal(1, "[%s] burst_len=%0d 은 256 이하이어야 합니다!", test_name, burst_len);

    $display("[%s] Burst 테스트 (len=%0d, 반복=%0d)",
             test_name, burst_len, num_bursts);

    repeat(num_bursts) begin
      base_addr = $urandom_range(0, 255 - burst_len);

      // ---- Phase 1: 연속 쓰기 ----
      $display("[%s] Burst 쓰기: base_addr=%0h, len=%0d",
               test_name, base_addr, burst_len);
      for (int i = 0; i < burst_len; i++) begin
        burst_data[i] = $urandom_range(0, 255);
        tr = new(base_addr + i, burst_data[i], 1'b1);
        tr.delay = 1;   // 최소 딜레이로 연속 접근
        drv.drive(tr);
        sb.check(tr, tr);   // 모델 업데이트
        @(posedge drv.vif.clk);
      end

      // ---- Phase 2: 연속 읽기 + 검증 ----
      $display("[%s] Burst 읽기 + 검증: base_addr=%0h",
               test_name, base_addr);
      for (int i = 0; i < burst_len; i++) begin
        tr = new(base_addr + i, 8'h00, 1'b0);
        drv.drive(tr);
        repeat(2) @(posedge drv.vif.clk);

        if (mon.observed_q.size() > 0) begin
          automatic BaseTransaction obs = mon.observed_q.pop_back();
          sb.check(tr, obs);
        end
      end
    end

    // ---- Phase 3: 랜덤 주소 스트레스 테스트 ----
    $display("[%s] 랜덤 스트레스 테스트 (20회)", test_name);
    repeat(20) begin
      tr = new();
      tr.randomize_tr();
      drv.drive(tr);
      sb.check(tr, tr);
      if (!tr.we) begin
        repeat(2) @(posedge drv.vif.clk);
        if (mon.observed_q.size() > 0) begin
          automatic BaseTransaction obs = mon.observed_q.pop_back();
          sb.check(tr, obs);
        end
      end
    end
  endtask
endclass

// --------------------------------------------------
// TB 통합: 다형성 핸들 교체 데모
// --------------------------------------------------
module tb_testcase_polymorphism;
  logic clk = 0;
  always #5 clk = ~clk;

  ram_if rif(.clk(clk));
  ram_dut dut (
    .clk(clk), .rst_n(rif.rst_n), .addr(rif.addr),
    .wdata(rif.wdata), .rdata(rif.rdata), .we(rif.we), .cs(rif.cs)
  );

  initial begin
    // ---- 공유 컴포넌트 생성 ----
    automatic RAMDriver      drv = new(rif);
    automatic RAMMonitor     mon = new(rif);
    automatic RAMScoreboard  sb  = new();

    // ---- 핵심: BaseTestcase 핸들 선언 ----
    // 이 한 줄이 다형성의 시작점!
    BaseTestcase tc;

    $display("=== Chapter 2 Example 4: 다형성 핸들 교체 데모 ===");
    $display("");

    // Monitor 백그라운드 실행
    fork mon.run(); join_none

    // ============================================
    // 테스트 1: RAMBasicTestcase 할당
    // ============================================
    $display("[다형성] tc = new RAMBasicTestcase()");
    tc = new RAMBasicTestcase(drv, mon, sb, 5);  // num_tests=5
    tc.execute();   // setup → run → teardown

    // ============================================
    // 테스트 2: 동일한 핸들(tc)에 RAMBurstTestcase 재할당!
    // ============================================
    $display("[다형성] tc = new RAMBurstTestcase()  ← 핸들 교체!");
    sb = new();     // Scoreboard 초기화 (새 테스트 시작)
    tc = new RAMBurstTestcase(drv, mon, sb, 4, 3);  // burst_len=4, num=3
    tc.execute();   // 동일한 tc.execute() 호출 — 내부 동작은 RAMBurstTestcase!

    $display("=== 다형성 핸들 교체 데모 완료 ===");
    $display("tc.execute() 하나의 호출로 완전히 다른 테스트가 실행됩니다!");
    $finish;
  end
endmodule
