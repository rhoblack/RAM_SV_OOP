// ============================================================
// Chapter 2 Example 2: RAMTransaction + RAMDriver (스캐폴딩 포함)
// 파일: code_examples/part2/chapter02_example2.sv
// 목적: BaseTransaction/BaseDriver를 상속해 RAM 전용 구현
// 호환: Questa Sim / VCS / Vivado Simulator
// ============================================================
// 📌 스캐폴딩 안내:
//   [FILL IN] 표시된 부분을 직접 채워 넣으세요.
//   완성 코드는 chapter02_example2_complete.sv에 있습니다.
// ============================================================

// (이 파일은 chapter02_example1.sv 의 ram_if, ram_dut, BaseTransaction,
//  BaseDriver, BaseMonitor 정의 이후에 컴파일됩니다)

// --------------------------------------------------
// RAMTransaction: BaseTransaction 상속
// 추가 기능: burst 모드, 랜덤화
// --------------------------------------------------
class RAMTransaction extends BaseTransaction;
  // ---- 추가 속성 (RAM 전용) ----
  int burst_len;       // 연속 접근 길이 (1 = 단일, >1 = burst)
  int setup_cycles;    // 셋업 사이클

  // ---- 생성자 (super.new 호출 필수!) ----
  function new(logic [7:0] a = 8'h00,
               logic [7:0] d = 8'h00,
               logic       w = 1'b0);
    super.new(a, d, w);  // 부모 생성자 호출 ← 이게 핵심!
    burst_len    = 1;
    setup_cycles = 0;
  endfunction

  // ---- display() 오버라이드 ----
  // 부모 메서드를 확장하여 추가 정보 출력
  virtual function void display();
    // [FILL IN] super.display() 를 먼저 호출하고,
    //           burst_len 을 추가로 출력하세요.
    // 힌트: super.display();
    //        $display("  └─ burst_len=%0d", burst_len);
    super.display();  // 부모 정보 먼저 출력
    if (burst_len > 1)
      $display("  └─ [BURST] burst_len=%0d, setup_cycles=%0d",
               burst_len, setup_cycles);
  endfunction

  // ---- 랜덤 트랜잭션 생성 ----
  // 실무에서는 constraint randomize()를 쓰지만, 여기서는 $urandom 사용
  function void randomize_tr();
    addr      = $urandom_range(0, 255);
    data      = $urandom_range(0, 255);
    we        = $urandom_range(0, 1);
    delay     = $urandom_range(1, 4);
    burst_len = 1;
  endfunction

  // ---- Burst 트랜잭션 생성 ----
  function void set_burst(int len);
    burst_len = len;
  endfunction

  // ---- copy() 오버라이드 ----
  virtual function BaseTransaction copy();
    RAMTransaction t = new(addr, data, we);
    t.delay       = this.delay;
    t.burst_len   = this.burst_len;
    t.setup_cycles = this.setup_cycles;
    return t;
  endfunction
endclass

// --------------------------------------------------
// RAMDriver: BaseDriver 상속
// 실제 RAM 인터페이스 시그널 드라이브
// --------------------------------------------------
class RAMDriver extends BaseDriver;
  int drive_count;  // 드라이브한 트랜잭션 수 (통계용)

  // ---- 생성자 ----
  function new(virtual ram_if _vif);
    super.new(_vif);   // 부모 생성자 호출
    drive_count = 0;
  endfunction

  // ---- reset() 오버라이드: RAM 초기화 시퀀스 ----
  virtual task reset();
    $display("[RAMDriver] 리셋 시퀀스 시작");
    vif.rst_n = 1'b0;
    vif.cs    = 1'b0;
    vif.we    = 1'b0;
    vif.addr  = 8'h00;
    vif.wdata = 8'h00;
    repeat(5) @(posedge vif.clk);  // 5클럭 리셋 유지
    vif.rst_n = 1'b1;
    @(posedge vif.clk);
    $display("[RAMDriver] 리셋 완료");
  endtask

  // ---- drive() 오버라이드: 트랜잭션 드라이브 ----
  virtual task drive(BaseTransaction tr);
    RAMTransaction ram_tr;

    // 타입 캐스팅: BaseTransaction → RAMTransaction
    // $cast 실패 시 치명적 오류 출력
    if (!$cast(ram_tr, tr))
      $fatal(1, "[RAMDriver] drive(): RAMTransaction 캐스팅 실패!");

    // [FILL IN] 딜레이 후 트랜잭션 드라이브
    // 힌트:
    //   1. wait_clk(ram_tr.delay) 로 딜레이 삽입
    //   2. vif.cs = 1 로 chip select 활성화
    //   3. vif.addr = ram_tr.addr 주소 설정
    //   4. vif.we = ram_tr.we 로 쓰기/읽기 선택
    //   5. if (ram_tr.we) vif.wdata = ram_tr.data 로 쓰기 데이터 설정
    //   6. @(posedge vif.clk) 으로 클럭 엣지 대기
    //   7. vif.cs = 0 으로 chip select 비활성화

    // --- 완성 코드 (학습 후 직접 입력해 보세요) ---
    wait_clk(ram_tr.delay);         // 딜레이 삽입
    vif.cs   = 1'b1;                // Chip Select 활성
    vif.addr = ram_tr.addr;         // 주소 설정
    vif.we   = ram_tr.we;           // 읽기/쓰기 선택
    if (ram_tr.we)
      vif.wdata = ram_tr.data;      // 쓰기 시 데이터 설정
    @(posedge vif.clk);             // 클럭 엣지에서 적용
    #1;                             // 셋업 타임 마진
    vif.cs   = 1'b0;                // Chip Select 비활성
    vif.we   = 1'b0;

    drive_count++;
    $display("[RAMDriver] 드라이브: addr=%0h data=%0h we=%0b (총 %0d회)",
             ram_tr.addr, ram_tr.data, ram_tr.we, drive_count);
  endtask
endclass

// --------------------------------------------------
// 테스트 모듈: RAMTransaction + RAMDriver 동작 확인
// --------------------------------------------------
module tb_ram_driver;
  logic clk = 0;
  always #5 clk = ~clk;

  ram_if rif(.clk(clk));
  ram_dut dut (
    .clk(clk), .rst_n(rif.rst_n), .addr(rif.addr),
    .wdata(rif.wdata), .rdata(rif.rdata), .we(rif.we), .cs(rif.cs)
  );

  initial begin
    automatic RAMDriver  drv = new(rif);
    automatic RAMTransaction tr;

    $display("=== Chapter 2 Example 2: RAMDriver 동작 확인 ===");

    // 1. 리셋
    drv.reset();

    // 2. 쓰기 트랜잭션
    tr = new(8'hA0, 8'hDE, 1'b1);  // addr=A0, data=DE, write
    tr.display();
    drv.drive(tr);
    @(posedge clk); @(posedge clk);

    // 3. 읽기 트랜잭션
    tr = new(8'hA0, 8'h00, 1'b0);  // addr=A0, read
    drv.drive(tr);
    @(posedge clk); @(posedge clk);

    $display("[확인] rdata = %0h (기대값: DE)", rif.rdata);

    // 4. 랜덤 트랜잭션 5회
    $display("--- 랜덤 트랜잭션 5회 ---");
    repeat(5) begin
      tr = new();
      tr.randomize_tr();
      tr.display();
      drv.drive(tr);
    end

    $display("=== RAMDriver 확인 완료 ===");
    $finish;
  end
endmodule
