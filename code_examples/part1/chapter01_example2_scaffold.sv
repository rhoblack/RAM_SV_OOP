// ============================================================
// 파일: chapter01_example2_scaffold.sv
// 목적: Transaction 클래스 스캐폴딩 — 수강생이 직접 채우는 버전
//       - TODO 부분을 직접 작성하면서 OOP 개념을 체화합니다
//       - 완성 코드: chapter01_example2.sv 참고
// 도구 호환: Vivado / Questa / VCS
// ============================================================

// ============================================================
// [실습] Transaction 클래스를 직접 완성하세요!
// 비유: 은행 전표 — 거래 정보를 하나의 문서에 담은 것
// ============================================================
class Transaction;

    // --------------------------------------------------------
    // TODO 1: 프로퍼티 추가
    // addr  — RAM 주소 (8비트)
    // data  — 읽거나 쓸 데이터 (8비트)
    // --------------------------------------------------------
    // 힌트: logic [7:0] 타입을 사용하세요
    // TODO: addr 프로퍼티 작성

    // TODO: data 프로퍼티 작성

    // TODO 2: is_write 프로퍼티 추가 (0=읽기, 1=쓰기)
    // 힌트: logic 타입 (1비트)
    // TODO: is_write 프로퍼티 작성


    // --------------------------------------------------------
    // TODO 3: 생성자 완성
    // new()가 호출될 때 addr, data, is_write를 초기화합니다
    // --------------------------------------------------------
    function new(
        logic [7:0] addr_in  = 8'h00,
        logic [7:0] data_in  = 8'h00,
        logic       write_in = 1'b0
    );
        // TODO: this.addr = ?
        // TODO: this.data = ?
        // TODO: this.is_write = ?
    endfunction

    // --------------------------------------------------------
    // TODO 4: print() 메서드 완성
    // 쓰기일 때: "[Transaction] WRITE addr=0xXX data=0xXX"
    // 읽기일 때: "[Transaction] READ  addr=0xXX"
    // --------------------------------------------------------
    function void print();
        if (this.is_write)
            // TODO: $display로 WRITE 메시지 출력
            ;
        else
            // TODO: $display로 READ 메시지 출력
            ;
    endfunction

endclass

// ============================================================
// RAM DUT (수정 불필요)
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
        if (we) mem[addr] <= wdata;
        else    rdata <= mem[addr];
    end
endmodule

// ============================================================
// Testbench: 완성된 Transaction 클래스를 자동으로 검증합니다
// 모든 TODO를 채운 후 실행하면 "PASS" 메시지가 출력됩니다
// ============================================================
module tb_transaction_scaffold;

    logic clk;
    logic we;
    logic [7:0] addr;
    logic [7:0] wdata;
    logic [7:0] rdata;

    ram_dut dut (
        .clk(clk), .we(we), .addr(addr), .wdata(wdata), .rdata(rdata)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    initial begin
        Transaction txn;

        we    = 0;
        addr  = 0;
        wdata = 0;

        $display("=== Transaction 스캐폴딩 실습 ===");

        // 검증 1: 객체 생성
        txn = new(8'h05, 8'hAB, 1'b1);
        txn.print();    // 기대: [Transaction] WRITE addr=0x05 data=0xab

        // 검증 2: 읽기 트랜잭션
        txn = new(8'h05, 8'h00, 1'b0);
        txn.print();    // 기대: [Transaction] READ  addr=0x05

        $display("=== TODO를 모두 채웠다면 위 출력이 보여야 합니다 ===");
        $display("=== 막히면 chapter01_example2.sv의 완성 코드를 참고하세요 ===");
        #10;
        $finish;
    end

endmodule
