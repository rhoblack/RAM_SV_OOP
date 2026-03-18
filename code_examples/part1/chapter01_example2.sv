// ============================================================
// 파일: chapter01_example2.sv
// 목적: Transaction 클래스 기초 예제 (스캐폴딩 포함)
//       - 1-2절 실습: OOP의 첫 번째 클래스 작성
//       - 클래스, 객체, 캡슐화 개념 실습
// 도구 호환: Vivado / Questa / VCS
// ============================================================

// ============================================================
// Transaction 클래스: RAM 하나의 동작(읽기 또는 쓰기)을 표현
// 비유: 은행 전표 — 거래 정보(금액, 계좌)를 하나의 문서에 담은 것
// ============================================================
class Transaction;

    // --------------------------------------------------------
    // 프로퍼티(Property): 클래스가 기억하는 데이터
    // local 키워드 = 캡슐화: 이 클래스 내부에서만 직접 접근 가능
    // --------------------------------------------------------
    local logic [7:0] addr;         // 접근할 RAM 주소 (0~255)
    local logic [7:0] data;         // 읽거나 쓸 데이터
    local logic       is_write;     // 1=쓰기, 0=읽기

    // --------------------------------------------------------
    // 생성자(Constructor): new() 호출 시 자동 실행
    // 객체가 만들어질 때 초기값을 설정하는 역할
    // --------------------------------------------------------
    function new(
        logic [7:0] addr_in  = 8'h00,   // 기본값: 주소 0
        logic [7:0] data_in  = 8'h00,   // 기본값: 데이터 0
        logic       write_in = 1'b0     // 기본값: 읽기 모드
    );
        this.addr     = addr_in;     // this = 현재 객체를 가리키는 포인터
        this.data     = data_in;
        this.is_write = write_in;
    endfunction

    // --------------------------------------------------------
    // 메서드(Method): 클래스가 할 수 있는 동작
    // 캡슐화: 내부 데이터는 숨기고, 메서드로만 접근하게 함
    // --------------------------------------------------------

    // 쓰기 트랜잭션으로 설정 (Setter 메서드)
    function void set_write(logic [7:0] a, logic [7:0] d);
        this.addr     = a;
        this.data     = d;
        this.is_write = 1'b1;       // 쓰기 모드로 설정
    endfunction

    // 읽기 트랜잭션으로 설정
    function void set_read(logic [7:0] a);
        this.addr     = a;
        this.data     = 8'h00;      // 읽기는 데이터 필드 불필요
        this.is_write = 1'b0;       // 읽기 모드로 설정
    endfunction

    // 주소 값 반환 (Getter 메서드)
    function logic [7:0] get_addr();
        return this.addr;
    endfunction

    // 데이터 값 반환
    function logic [7:0] get_data();
        return this.data;
    endfunction

    // 쓰기 여부 반환
    function logic get_is_write();
        return this.is_write;
    endfunction

    // 트랜잭션 내용을 문자열로 출력 (디버깅용)
    function void print();
        if (this.is_write)
            $display("[Transaction] WRITE addr=0x%02h data=0x%02h", addr, data);
        else
            $display("[Transaction] READ  addr=0x%02h", addr);
    endfunction

endclass

// ============================================================
// RAM DUT (1-1절과 동일)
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
            mem[addr] <= wdata;
        else
            rdata <= mem[addr];
    end
endmodule

// ============================================================
// Testbench: Transaction 클래스 사용 방법 실습
// ============================================================
module tb_transaction_class;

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

    // --------------------------------------------------------
    // Transaction 객체를 이용한 테스트
    // 비유: 전표(Transaction)를 작성한 뒤 창구(DUT)에 제출
    // --------------------------------------------------------
    initial begin
        Transaction txn;            // 핸들(handle) 선언: 아직 객체가 없음
        Transaction write_txn;      // 쓰기 전표용 핸들
        Transaction read_txn;       // 읽기 전표용 핸들

        we    = 0;
        addr  = 0;
        wdata = 0;

        $display("=== Transaction 클래스 실습 ===");

        // ---- 1단계: 객체 생성 (new() 호출) ----
        // new()를 호출해야 비로소 메모리에 객체가 만들어짐
        txn = new();                // 기본값으로 생성
        txn.print();                // 출력: READ addr=0x00

        // ---- 2단계: 생성자 인수로 초기화 ----
        write_txn = new(8'h0A, 8'hBB, 1'b1);   // 주소0x0A, 데이터0xBB, 쓰기
        write_txn.print();          // 출력: WRITE addr=0x0A data=0xBB

        // ---- 3단계: Setter 메서드로 설정 ----
        read_txn = new();
        read_txn.set_read(8'h0A);   // 주소 0x0A 읽기로 설정
        read_txn.print();           // 출력: READ  addr=0x0A

        // ---- 4단계: 트랜잭션을 DUT에 실제 적용 ----
        // 쓰기 실행
        @(posedge clk);
        we    = write_txn.get_is_write();   // 쓰기 모드
        addr  = write_txn.get_addr();       // 주소 가져오기
        wdata = write_txn.get_data();       // 데이터 가져오기
        @(posedge clk);

        // 읽기 실행
        we   = read_txn.get_is_write();     // 읽기 모드 (0)
        addr = read_txn.get_addr();         // 같은 주소
        @(posedge clk);
        @(negedge clk);

        // 검증
        if (rdata === write_txn.get_data())
            $display("PASS: 쓴 값(0x%02h)과 읽은 값(0x%02h) 일치!", write_txn.get_data(), rdata);
        else
            $display("FAIL: 예상=0x%02h, 실제=0x%02h", write_txn.get_data(), rdata);

        // ---- 5단계: 캡슐화 확인 ----
        // 아래 코드는 컴파일 에러 — 직접 접근 불가 (캡슐화!)
        // txn.addr = 8'hFF;   // ERROR: 'addr' is local to class Transaction

        $display("=== 완료: Transaction 클래스로 쓰기/읽기 검증 성공 ===");
        #10;
        $finish;
    end

endmodule
