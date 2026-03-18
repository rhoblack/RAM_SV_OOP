// ============================================================
// Chapter 2 Example 1: Base Classes (BaseTransaction, BaseDriver, BaseMonitor)
// 파일: code_examples/part2/chapter02_example1.sv
// 목적: 상속 계층의 최상위 추상 클래스 정의
// 호환: Questa Sim / VCS / Vivado Simulator
// ============================================================

// --------------------------------------------------
// RAM 인터페이스 정의 (공용)
// --------------------------------------------------
interface ram_if (input logic clk);
  logic        rst_n;    // 리셋 (active low)
  logic [7:0]  addr;     // 주소 버스 8비트 → 256개 위치
  logic [7:0]  wdata;    // 쓰기 데이터
  logic [7:0]  rdata;    // 읽기 데이터 (RAM 출력)
  logic        we;       // Write Enable (1=쓰기, 0=읽기)
  logic        cs;       // Chip Select (1=활성)
endinterface

// --------------------------------------------------
// 간단한 RAM DUT (시뮬레이션용)
// --------------------------------------------------
module ram_dut (
  input  logic        clk,
  input  logic        rst_n,
  input  logic [7:0]  addr,
  input  logic [7:0]  wdata,
  output logic [7:0]  rdata,
  input  logic        we,
  input  logic        cs
);
  logic [7:0] mem [0:255]; // 256 x 8비트 메모리

  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      // 리셋: 모든 메모리를 0으로 초기화
      for (int i = 0; i < 256; i++) mem[i] <= 8'h00;
      rdata <= 8'h00;
    end else if (cs) begin
      if (we)
        mem[addr] <= wdata;  // 쓰기
      else
        rdata <= mem[addr];  // 읽기
    end
  end
endmodule

// --------------------------------------------------
// BaseTransaction: 모든 트랜잭션의 추상 기반 클래스
// 비유: "택배 주문서" — 어떤 물건(데이터)을 어디(주소)로 보낼지 기록
// --------------------------------------------------
class BaseTransaction;
  // ---- 공통 속성 ----
  logic [7:0] addr;    // 주소 (택배 배송지)
  logic [7:0] data;    // 데이터 (택배 물건 내용물)
  logic       we;      // Write Enable: 1=쓰기, 0=읽기 (발송/수령)
  int         delay;   // 클럭 딜레이 (배송 시간)

  // ---- 생성자 ----
  function new(logic [7:0] a = 8'h00,
               logic [7:0] d = 8'h00,
               logic       w = 1'b0);
    addr  = a;
    data  = d;
    we    = w;
    delay = 1;  // 기본 딜레이: 1클럭
  endfunction

  // ---- 가상 메서드 (서브클래스에서 재정의 가능) ----
  // virtual: 다형성을 위해 반드시 virtual 선언
  virtual function void display();
    $display("[BaseTransaction] addr=%0h data=%0h we=%0b delay=%0d",
             addr, data, we, delay);
  endfunction

  // 복사 메서드: 현재 트랜잭션을 새 객체로 복사
  virtual function BaseTransaction copy();
    BaseTransaction t = new(addr, data, we);
    t.delay = this.delay;
    return t;
  endfunction
endclass

// --------------------------------------------------
// BaseDriver: 모든 Driver의 추상 기반 클래스
// 비유: "배송 기사" — 주문서(Transaction)를 받아 실제 배달(인터페이스 드라이브) 수행
// --------------------------------------------------
class BaseDriver;
  // ---- 공통 속성 ----
  virtual ram_if vif;    // 인터페이스 핸들 (virtual 필수)
  int clk_period = 10;   // 클럭 주기 (기본 10ns)

  // ---- 생성자 ----
  function new(virtual ram_if _vif);
    this.vif = _vif;
  endfunction

  // ---- 가상 메서드: 서브클래스에서 반드시 구현 ----
  virtual task drive(BaseTransaction tr);
    // 추상 메서드 - 서브클래스에서 오버라이드
    $fatal(1, "[BaseDriver] drive() must be overridden in subclass!");
  endtask

  virtual task reset();
    // 추상 메서드 - 서브클래스에서 오버라이드
    $fatal(1, "[BaseDriver] reset() must be overridden in subclass!");
  endtask

  // ---- 클럭 엣지 대기 (공통 유틸리티) ----
  task wait_clk(int n = 1);
    repeat(n) @(posedge vif.clk);
  endtask
endclass

// --------------------------------------------------
// BaseMonitor: 모든 Monitor의 추상 기반 클래스
// 비유: "CCTV/감시자" — 창고(RAM) 앞에서 모든 거래를 녹화
// --------------------------------------------------
class BaseMonitor;
  // ---- 공통 속성 ----
  virtual ram_if vif;          // 인터페이스 핸들
  BaseTransaction observed_q[$]; // 관찰한 트랜잭션 큐 (CCTV 녹화본)

  // ---- 생성자 ----
  function new(virtual ram_if _vif);
    this.vif = _vif;
  endfunction

  // ---- 가상 메서드: 서브클래스에서 구현 ----
  virtual task run();
    $fatal(1, "[BaseMonitor] run() must be overridden in subclass!");
  endtask

  virtual function BaseTransaction capture();
    $fatal(1, "[BaseMonitor] capture() must be overridden!");
    return null;
  endfunction

  // ---- 큐 초기화 (공통 유틸리티) ----
  function void clear_queue();
    observed_q.delete();
  endfunction

  function int get_count();
    return observed_q.size();
  endfunction
endclass

// --------------------------------------------------
// 테스트 모듈: Base 클래스 동작 확인
// --------------------------------------------------
module tb_base_classes;
  logic clk = 0;
  always #5 clk = ~clk;  // 10ns 주기 클럭

  ram_if rif(.clk(clk));

  // RAM DUT 인스턴스
  ram_dut dut (
    .clk   (clk),
    .rst_n (rif.rst_n),
    .addr  (rif.addr),
    .wdata (rif.wdata),
    .rdata (rif.rdata),
    .we    (rif.we),
    .cs    (rif.cs)
  );

  initial begin
    $display("=== Chapter 2 Example 1: Base Classes 동작 확인 ===");

    // BaseTransaction 생성 테스트
    begin
      BaseTransaction tr;
      tr = new(8'hA5, 8'h3C, 1'b1);  // addr=A5, data=3C, write
      tr.display();  // 출력: [BaseTransaction] addr=a5 data=3c we=1 delay=1

      // 복사 테스트
      begin
        BaseTransaction tr2 = tr.copy();
        tr2.addr = 8'hFF;
        $display("원본: addr=%0h, 복사본: addr=%0h", tr.addr, tr2.addr);
      end
    end

    $display("=== Base 클래스 확인 완료 — RAMTransaction/Driver/Monitor 상속 준비 ===");
    $finish;
  end
endmodule
