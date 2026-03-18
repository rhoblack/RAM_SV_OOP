// ============================================================
// 파일: chapter01_example3.sv
// 목적: Driver / Monitor / Scoreboard 컴포넌트 분리 예제
//       - 1-3절 실습: OOP 검증 아키텍처 이해
//       - 각 컴포넌트의 역할과 분리의 이점 시연
// Simulator: Questa / VCS (Vivado xsim ref 지원 제한)
// ============================================================

// ============================================================
// Transaction 클래스 (1-2절에서 가져옴)
// ============================================================
class Transaction;
    // 단순화를 위해 public (캡슐화는 example2.sv에서 학습)
    logic [7:0] addr;
    logic [7:0] data;
    logic       is_write;

    function new(logic [7:0] a=0, logic [7:0] d=0, logic w=0);
        addr     = a;
        data     = d;
        is_write = w;
    endfunction

    function void print(string tag="");
        if (is_write)
            $display("[%s] WRITE addr=0x%02h data=0x%02h", tag, addr, data);
        else
            $display("[%s] READ  addr=0x%02h data=0x%02h", tag, addr, data);
    endfunction
endclass

// ============================================================
// Driver 클래스: RAM 인터페이스에 트랜잭션을 구동(Drive)하는 역할
// 비유: 시험감독관 — 지시에 따라 시험을 진행시키는 역할
// ============================================================
class Driver;

    // 실제 UVM에서는 virtual interface를 사용; 여기서는 단순화
    // virtual interface는 Day 2에서 학습합니다.

    int tx_count;               // 드라이빙한 트랜잭션 수 카운터

    function new();
        tx_count = 0;           // 초기화
    endfunction

    // 트랜잭션을 받아서 RAM에 신호를 구동하는 메서드
    // ref 파라미터: 모듈 신호를 클래스 내부에서 직접 구동하기 위해 사용
    task drive(
        Transaction txn,        // 처리할 트랜잭션
        ref logic       clk,    // 클락 참조
        ref logic       we,     // 쓰기 활성화 신호 참조
        ref logic [7:0] addr,   // 주소 신호 참조
        ref logic [7:0] wdata   // 쓰기 데이터 신호 참조
    );
        @(posedge clk);         // 클락 상승 에지에서 신호 설정
        we    = txn.is_write;   // 트랜잭션의 is_write를 신호에 적용
        addr  = txn.addr;       // 트랜잭션의 주소를 신호에 적용
        wdata = txn.data;       // 트랜잭션의 데이터를 신호에 적용

        txn.print("Driver");    // 드라이빙한 내용 출력
        tx_count++;             // 카운터 증가
    endtask

    // 통계 출력
    function void report();
        $display("[Driver] 총 %0d개 트랜잭션 드라이빙 완료", tx_count);
    endfunction

endclass

// ============================================================
// Monitor 클래스: RAM 인터페이스를 관찰하고 트랜잭션을 수집
// 비유: 채점관 — 진행 상황을 보고 기록하는 역할
// ============================================================
class Monitor;

    Transaction observed_txns[$];   // 관찰한 트랜잭션 큐(Queue)
    int obs_count;                  // 관찰한 트랜잭션 수

    function new();
        obs_count = 0;
    endfunction

    // 쓰기 트랜잭션 관찰: posedge clk 이후 negedge에서 we/addr/wdata 샘플링
    task observe_write(
        ref logic       clk,
        ref logic       we,
        ref logic [7:0] addr,
        ref logic [7:0] wdata
    );
        Transaction t;
        @(negedge clk);             // posedge 이후 negedge에서 안정된 값 샘플링
        t = new();
        t.is_write = we;
        t.addr     = addr;
        t.data     = wdata;         // 쓰기: wdata 기록
        observed_txns.push_back(t); // 큐에 저장 ($ = 마지막 인덱스)
        t.print("Monitor");
        obs_count++;
    endtask

    // 읽기 트랜잭션 관찰: RAM은 posedge에서 rdata를 갱신하므로
    // addr을 구동한 posedge 이후, 다음 posedge까지 기다려야 rdata가 유효함
    // 타이밍: posedge(addr 구동) → negedge → posedge(rdata 유효) → negedge(샘플링)
    task observe_read(
        ref logic       clk,
        ref logic       we,
        ref logic [7:0] addr,
        ref logic [7:0] rdata       // 읽기 결과
    );
        Transaction t;
        @(posedge clk);             // 다음 posedge까지 대기 (rdata 갱신 시점)
        @(negedge clk);             // negedge에서 안정된 rdata 샘플링
        t = new();
        t.is_write = 1'b0;
        t.addr     = addr;
        t.data     = rdata;         // 읽기: rdata 기록
        observed_txns.push_back(t);
        t.print("Monitor");
        obs_count++;
    endtask

    // 마지막으로 관찰한 트랜잭션 반환
    function Transaction get_last();
        if (observed_txns.size() > 0)
            return observed_txns[$];    // $ = 마지막 인덱스
        else
            return null;
    endfunction

    function void report();
        $display("[Monitor] 총 %0d개 트랜잭션 관찰 완료", obs_count);
    endfunction

endclass

// ============================================================
// Scoreboard 클래스: 예상값과 실제값을 비교하여 Pass/Fail 판정
// 비유: 정답지와 비교표 — 정답(예상값)과 실제 답(관찰값)을 대조
// ============================================================
class Scoreboard;

    int pass_count;             // 통과한 테스트 수
    int fail_count;             // 실패한 테스트 수

    // 내부 예상값 저장소 (주소 → 예상 데이터 매핑)
    logic [7:0] expected_mem [logic [7:0]];     // 연관 배열(Associative Array)

    function new();
        pass_count = 0;
        fail_count = 0;
    endfunction

    // 드라이버가 쓰기 수행 시 호출 → 예상값 갱신
    function void predict_write(logic [7:0] addr, logic [7:0] data);
        expected_mem[addr] = data;              // 예상값 저장
        $display("[Scoreboard] 예상: addr=0x%02h → data=0x%02h 저장", addr, data);
    endfunction

    // 모니터가 읽기 결과 수집 시 호출 → 예상값과 비교
    function void check_read(logic [7:0] addr, logic [7:0] actual_data);
        logic [7:0] expected;

        if (!expected_mem.exists(addr)) begin
            $display("[Scoreboard] SKIP: addr=0x%02h 예상값 없음 (아직 쓰지 않은 주소)", addr);
            return;
        end

        expected = expected_mem[addr];

        if (actual_data === expected) begin
            $display("[Scoreboard] PASS: addr=0x%02h, 예상=0x%02h, 실제=0x%02h",
                     addr, expected, actual_data);
            pass_count++;
        end else begin
            $display("[Scoreboard] FAIL: addr=0x%02h, 예상=0x%02h, 실제=0x%02h",
                     addr, expected, actual_data);
            fail_count++;
        end
    endfunction

    // 최종 결과 요약
    function void report();
        $display("[Scoreboard] 결과: %0d PASS / %0d FAIL", pass_count, fail_count);
        if (fail_count == 0)
            $display("[Scoreboard] 전체 검증 통과!");
        else
            $display("[Scoreboard] 실패 항목 확인 필요!");
    endfunction

endclass

// ============================================================
// RAM DUT
// ============================================================
module ram_dut #(
    parameter ADDR_WIDTH = 8,
    parameter DATA_WIDTH = 8
)(
    input  logic                  clk,
    input  logic                  we,
    input  logic [ADDR_WIDTH-1:0] addr,
    input  logic [DATA_WIDTH-1:0] wdata,
    output logic [DATA_WIDTH-1:0] rdata
);
    logic [DATA_WIDTH-1:0] mem [0:2**ADDR_WIDTH-1];

    always_ff @(posedge clk) begin
        if (we)
            mem[addr] <= wdata;     // 쓰기: posedge에서 mem 갱신
        else
            rdata <= mem[addr];     // 읽기: posedge에서 rdata 갱신 (1클락 지연)
    end
endmodule

// ============================================================
// Testbench: Driver / Monitor / Scoreboard 협업 시연
//
// 타이밍 다이어그램 (10ns 클락 기준):
//
//   clk    __|‾|__|‾|__|‾|__|‾|__
//   cycle      N   N+1  N+2  N+3
//
// [쓰기 시퀀스] — fork-join 사용 (Driver 구동과 Monitor 관찰이 같은 사이클)
//   posedge N  : Driver → we=1, addr, wdata 신호 설정
//   negedge N  : Monitor → we/addr/wdata 안정 후 샘플링
//
// [읽기 시퀀스] — 순차 호출 (race condition 방지)
//   posedge N+1: Driver → we=0, addr 신호 설정  ← drv.drive() 반환
//   posedge N+2: RAM always_ff → rdata = mem[addr] 갱신
//   negedge N+2: Monitor → 안정된 rdata 샘플링  ← mon.observe_read() 반환
//
//   이유: fork로 동시 시작하면 Driver와 Monitor 모두 posedge N+1을 잡아
//         Monitor가 rdata 갱신 전(negedge N+1)에 샘플링하는 race condition 발생.
//         순차 호출로 Driver 완료 후 Monitor가 다음 posedge를 기다리도록 보장.
// ============================================================
module tb_oop_components;

    logic clk;
    logic we;
    logic [7:0] addr;
    logic [7:0] wdata;
    logic [7:0] rdata;

    ram_dut dut (
        .clk(clk), .we(we), .addr(addr), .wdata(wdata), .rdata(rdata)
    );

    initial clk = 0;
    always #5 clk = ~clk;   // 10ns 주기 클락

    initial begin
        // 세 컴포넌트 객체 생성
        Driver     drv = new();         // 시험감독관 생성
        Monitor    mon = new();         // 채점관 생성
        Scoreboard scb = new();         // 정답지 생성

        Transaction t;

        we    = 0;
        addr  = 0;
        wdata = 0;

        $display("=== OOP 컴포넌트 분리 검증 시작 ===");
        $display("(각 컴포넌트가 독립적으로 동작합니다)");

        // ---- 테스트 시퀀스 1: 쓰기 ----
        // fork-join: 두 task를 동시에 시작하고 둘 다 끝날 때까지 대기
        // Driver와 Monitor가 같은 클락 이벤트를 각각 독립적으로 관찰
        t = new(8'h20, 8'hCA, 1'b1);   // 주소0x20에 0xCA 쓰기
        fork
            drv.drive(t, clk, we, addr, wdata);         // posedge에서 신호 구동
            mon.observe_write(clk, we, addr, wdata);    // negedge에서 쓰기 샘플링
        join

        // Scoreboard에 쓰기 예상값 등록
        scb.predict_write(t.addr, t.data);

        // ---- 테스트 시퀀스 2: 읽기 (순차 호출) ----
        // fork 사용 금지: 동시 시작 시 Driver와 Monitor가 같은 posedge를 잡아
        // Monitor가 rdata 갱신 전(negedge N)에 샘플링하는 race condition 발생
        //
        // 올바른 순서:
        //   1) drv.drive()  — posedge N+1에서 we=0, addr 설정 후 반환
        //   2) mon.observe_read() — posedge N+2(rdata 갱신) 후 negedge N+2에서 샘플링
        t = new(8'h20, 8'h00, 1'b0);   // 주소0x20 읽기 트랜잭션
        drv.drive(t, clk, we, addr, wdata);     // Step 1: 읽기 신호 구동 (순차)
        mon.observe_read(clk, we, addr, rdata); // Step 2: rdata 갱신 후 샘플링 (순차)

        // Monitor가 수집한 마지막 트랜잭션(읽기 결과)으로 검증
        begin
            Transaction last = mon.get_last();
            if (last != null)
                scb.check_read(last.addr, last.data);
        end

        // ---- 결과 보고서 ----
        drv.report();
        mon.report();
        scb.report();

        $display("=== 검증 완료 ===");
        #10;
        $finish;
    end

endmodule
