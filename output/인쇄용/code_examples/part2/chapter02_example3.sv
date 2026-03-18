// ============================================================
// Chapter 2 Example 3: RAMMonitor + RAMScoreboard (3단계 스캐폴딩)
// 파일: code_examples/part2/chapter02_example3.sv
// 목적: Monitor/Scoreboard 단계별 구현 (Step 1→2→3)
// 호환: Questa Sim / VCS / Vivado Simulator
// ============================================================
// 📌 학습 방법:
//   Step 1: BaseScoreboard → 단순 비교 scoreboard 완성
//   Step 2: Step 1 확장 → 시퀀스 추적 추가
//   Step 3: Step 2 확장 → 에러 카운팅 + 리포트 완성
// ============================================================

// (chapter02_example1.sv + chapter02_example2.sv 이후 컴파일)

// --------------------------------------------------
// RAMMonitor: BaseMonitor 상속
// 비유: "CCTV" — 창고(RAM) 앞에서 모든 입출력 기록
// --------------------------------------------------
class RAMMonitor extends BaseMonitor;
  int capture_count;   // 총 캡처 횟수

  function new(virtual ram_if _vif);
    super.new(_vif);
    capture_count = 0;
  endfunction

  // ---- capture(): 인터페이스에서 트랜잭션 캡처 ----
  // 클럭 엣지에서 cs=1 상태를 관찰하여 트랜잭션 생성
  // [스캐폴딩 20%] 아래 빈칸을 채워 capture()를 완성하세요.
  //   힌트:
  //     1. RAMTransaction observed = new() 로 트랜잭션 생성
  //     2. vif.addr, vif.we 를 observed에 대입
  //     3. vif.we 가 1이면 observed.data = vif.wdata (쓰기 데이터 캡처)
  //        vif.we 가 0이면 observed.data = vif.rdata (읽기 데이터 캡처)
  //     4. capture_count++ 후 return observed
  virtual function BaseTransaction capture();
    RAMTransaction observed = new();
    /* [FILL IN] observed.addr, observed.we 대입 */
    observed.addr = vif.addr;
    observed.we   = vif.we;
    /* [FILL IN] we 값에 따라 wdata/rdata 선택 */
    if (vif.we)
      observed.data = vif.wdata;   // 쓰기: 쓰기 데이터 캡처
    else
      observed.data = vif.rdata;   // 읽기: 읽기 데이터 캡처
    capture_count++;
    return observed;
  endfunction

  // ---- run(): 지속적으로 버스 모니터링 ----
  // fork/join_none 으로 백그라운드 실행
  // 주의: virtual interface(vif)를 통해 모듈 신호에 접근합니다.
  //       클래스 안에서 하드웨어 신호를 참조하려면 반드시 virtual interface가 필요합니다.
  //       Day 3에서 virtual interface 심화학습을 다룹니다.
  virtual task automatic run();
    forever begin
      @(posedge vif.clk);
      if (vif.cs) begin        // Chip Select 활성 시 캡처
        #1;                    // 셋업 타임 대기
        begin
          automatic BaseTransaction tr = capture();
          observed_q.push_back(tr);   // 큐에 저장 (CCTV 녹화)
          $display("[RAMMonitor] 캡처: addr=%0h data=%0h we=%0b",
                   tr.addr, tr.data, tr.we);
        end
      end
    end
  endtask
endclass

// ==============================================================
// Step 1: BaseScoreboard — 단순 비교 (read == expected)
// ==============================================================
class BaseScoreboard;
  int err_cnt  = 0;
  int pass_cnt = 0;

  // ---- check(): 기대값과 실제값 비교 ----
  // 가장 단순한 형태: 예상 트랜잭션 vs 실제 관찰 트랜잭션 1:1 비교
  virtual function void check(BaseTransaction expected,
                               BaseTransaction observed);
    if (expected.data === observed.data) begin
      pass_cnt++;
      $display("[SB-Step1] PASS: addr=%0h, exp=%0h, got=%0h",
               expected.addr, expected.data, observed.data);
    end else begin
      err_cnt++;
      $display("[SB-Step1] FAIL: addr=%0h, exp=%0h, got=%0h  <-- 오류!",
               expected.addr, expected.data, observed.data);
    end
  endfunction

  virtual function void report();
    $display("=========================================");
    $display("[Scoreboard] 검증 결과: PASS=%0d, FAIL=%0d", pass_cnt, err_cnt);
    if (err_cnt == 0)
      $display("[Scoreboard] *** 모든 테스트 통과! ***");
    else
      $display("[Scoreboard] *** %0d개 오류 발견 ***", err_cnt);
    $display("=========================================");
  endfunction
endclass

// ==============================================================
// Step 2: RAMScoreboard_v2 — 시퀀스 추적 추가
// (Step 1의 BaseScoreboard를 상속하여 확장)
// ==============================================================
class RAMScoreboard_v2 extends BaseScoreboard;
  // ---- 추가: 메모리 모델 (창고 재고 대장) ----
  // 쓰기할 때마다 모델 업데이트, 읽기 시 모델 값과 비교
  logic [7:0] mem_model [0:255];
  int         transaction_seq;   // 트랜잭션 시퀀스 번호

  function new();
    // 메모리 모델 초기화 (리셋 후 상태)
    for (int i = 0; i < 256; i++) mem_model[i] = 8'h00;
    transaction_seq = 0;
  endfunction

  // ---- check() 오버라이드: 메모리 모델 기반 검증 ----
  virtual function void check(BaseTransaction expected,
                               BaseTransaction observed);
    RAMTransaction ram_tr;
    transaction_seq++;

    if (!$cast(ram_tr, observed))
      $fatal(1, "[SB-v2] 캐스팅 실패");

    if (ram_tr.we) begin
      // 쓰기: 메모리 모델 업데이트
      mem_model[ram_tr.addr] = ram_tr.data;
      $display("[SB-v2 #%0d] WRITE: addr=%0h, data=%0h → 모델 업데이트",
               transaction_seq, ram_tr.addr, ram_tr.data);
    end else begin
      // 읽기: 메모리 모델과 비교
      if (ram_tr.data === mem_model[ram_tr.addr]) begin
        pass_cnt++;
        $display("[SB-v2 #%0d] READ PASS: addr=%0h, exp=%0h, got=%0h",
                 transaction_seq, ram_tr.addr,
                 mem_model[ram_tr.addr], ram_tr.data);
      end else begin
        err_cnt++;
        $display("[SB-v2 #%0d] READ FAIL: addr=%0h, exp=%0h, got=%0h  <-- 오류!",
                 transaction_seq, ram_tr.addr,
                 mem_model[ram_tr.addr], ram_tr.data);
      end
    end
  endfunction
endclass

// ==============================================================
// Step 3: RAMScoreboard — 에러 카운팅 + 리포트 완성
// (Step 2 확장: 상세 통계 및 오류 로그)
// ==============================================================
class RAMScoreboard extends RAMScoreboard_v2;
  // ---- 추가 통계 ----
  int write_cnt;
  int read_cnt;

  // 오류 로그: 오류 발생 시 기록 (최대 10개)
  string error_log[$];

  function new();
    super.new();
    write_cnt = 0;
    read_cnt  = 0;
  endfunction

  // ---- check() 오버라이드: 통계 + 오류 로그 추가 ----
  virtual function void check(BaseTransaction expected,
                               BaseTransaction observed);
    RAMTransaction ram_tr;
    transaction_seq++;

    if (!$cast(ram_tr, observed))
      $fatal(1, "[RAMScoreboard] 캐스팅 실패");

    if (ram_tr.we) begin
      // 쓰기
      write_cnt++;
      mem_model[ram_tr.addr] = ram_tr.data;
      $display("[SB #%0d] WRITE: addr=%0h, data=%0h",
               transaction_seq, ram_tr.addr, ram_tr.data);
    end else begin
      // 읽기 + 검증
      read_cnt++;
      if (ram_tr.data === mem_model[ram_tr.addr]) begin
        pass_cnt++;
        $display("[SB #%0d] READ PASS: addr=%0h, exp=%0h, got=%0h",
                 transaction_seq, ram_tr.addr,
                 mem_model[ram_tr.addr], ram_tr.data);
      end else begin
        err_cnt++;
        // 오류 로그 저장 (최대 10개)
        if (error_log.size() < 10)
          error_log.push_back($sformatf(
            "Seq#%0d: addr=%0h exp=%0h got=%0h",
            transaction_seq, ram_tr.addr,
            mem_model[ram_tr.addr], ram_tr.data));

        $display("[SB #%0d] READ FAIL: addr=%0h, exp=%0h, got=%0h  <-- *** 오류! ***",
                 transaction_seq, ram_tr.addr,
                 mem_model[ram_tr.addr], ram_tr.data);
      end
    end
  endfunction

  // ---- report() 오버라이드: 상세 리포트 ----
  virtual function void report();
    $display("");
    $display("=========================================================");
    $display("[RAMScoreboard] ===  최종 검증 리포트  ===");
    $display("---------------------------------------------------------");
    $display("  총 트랜잭션: %0d  (쓰기: %0d, 읽기: %0d)",
             transaction_seq, write_cnt, read_cnt);
    $display("  검증 결과  : PASS=%0d, FAIL=%0d", pass_cnt, err_cnt);
    $display("---------------------------------------------------------");
    if (err_cnt == 0) begin
      $display("  ★ 모든 읽기 검증 통과! RAM 동작 정상 ★");
    end else begin
      $display("  ★ %0d개 오류 발견! 오류 상세:", err_cnt);
      foreach (error_log[i])
        $display("    [오류 %0d] %s", i+1, error_log[i]);
    end
    $display("=========================================================");
    $display("");
  endfunction
endclass

// --------------------------------------------------
// 테스트 모듈: Monitor + Scoreboard 단계별 확인
// --------------------------------------------------
module tb_monitor_scoreboard;
  logic clk = 0;
  always #5 clk = ~clk;

  ram_if rif(.clk(clk));
  ram_dut dut (
    .clk(clk), .rst_n(rif.rst_n), .addr(rif.addr),
    .wdata(rif.wdata), .rdata(rif.rdata), .we(rif.we), .cs(rif.cs)
  );

  initial begin
    automatic RAMDriver      drv = new(rif);
    automatic RAMMonitor     mon = new(rif);
    automatic RAMScoreboard  sb  = new();
    automatic RAMTransaction tr;

    $display("=== Chapter 2 Example 3: Monitor + Scoreboard 동작 확인 ===");

    // Monitor 백그라운드 실행
    fork
      mon.run();
    join_none

    // 리셋
    drv.reset();
    @(posedge clk);

    // --- 쓰기 3회 ---
    // 주의: foreach({...}[i]) 구문은 일부 구버전 시뮬레이터 미지원
    //       호환성을 위해 배열 변수를 먼저 선언 후 for 루프 사용
    $display("\n--- 쓰기 3회 ---");
    begin
      automatic logic [7:0] addrs[3] = '{8'hA0, 8'hB1, 8'hC2};
      automatic logic [7:0] datas[3] = '{8'hDE, 8'hAD, 8'hBE};
      for (int i = 0; i < 3; i++) begin
        tr = new(addrs[i], datas[i], 1'b1);
        drv.drive(tr);
        // Scoreboard에 쓰기 트랜잭션 통보 (메모리 모델 업데이트)
        sb.check(tr, tr);  // 쓰기는 expected==observed
        @(posedge clk); @(posedge clk);
      end
    end

    // --- 읽기 검증 3회 ---
    $display("\n--- 읽기 검증 3회 ---");
    begin
      automatic logic [7:0] read_addrs[3] = '{8'hA0, 8'hB1, 8'hC2};
      foreach (read_addrs[i]) begin
        // 읽기 드라이브
        tr = new(read_addrs[i], 8'h00, 1'b0);
        drv.drive(tr);
        @(posedge clk); @(posedge clk);

        // Monitor가 캡처한 마지막 항목으로 검증
        if (mon.observed_q.size() > 0) begin
          automatic BaseTransaction obs = mon.observed_q.pop_back();
          sb.check(tr, obs);
        end
      end
    end

    // --- 최종 리포트 ---
    sb.report();

    $display("[Monitor 통계] 총 캡처: %0d회", mon.capture_count);
    $finish;
  end
endmodule
