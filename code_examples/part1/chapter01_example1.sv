// ============================================================
// 파일: chapter01_example1.sv
// 목적: 절차형(Procedural) RAM 검증 testbench 예제
//       - OOP를 도입하기 전 전통적인 방식
//       - 1-1절 실습: 기본 RAM 읽기/쓰기 검증
// 도구 호환: Vivado / Questa / VCS
// ============================================================

// RAM 인터페이스 정의
interface ram_if #(
    parameter ADDR_WIDTH = 8,   // 주소 비트 수 (256개 주소)
    parameter DATA_WIDTH = 8    // 데이터 비트 수 (8비트 = 1바이트)
)(
    input logic clk             // 클락 신호
);
    logic                  we;       // 쓰기 활성화 (Write Enable)
    logic [ADDR_WIDTH-1:0] addr;     // 주소 버스
    logic [DATA_WIDTH-1:0] wdata;    // 쓰기 데이터
    logic [DATA_WIDTH-1:0] rdata;    // 읽기 데이터 (RAM에서 출력)
endinterface

// ============================================================
// RAM DUT (Design Under Test) — 검증 대상 모듈
// ============================================================
module ram_dut #(
    parameter ADDR_WIDTH = 8,
    parameter DATA_WIDTH = 8
)(
    input  logic                  clk,
    input  logic                  we,      // 1=쓰기, 0=읽기
    input  logic [ADDR_WIDTH-1:0] addr,    // 접근할 주소
    input  logic [DATA_WIDTH-1:0] wdata,   // 저장할 데이터
    output logic [DATA_WIDTH-1:0] rdata    // 읽어온 데이터
);
    // 내부 메모리 배열: 2^8 = 256개 위치, 각 8비트
    logic [DATA_WIDTH-1:0] mem [0:2**ADDR_WIDTH-1];

    always_ff @(posedge clk) begin
        if (we)
            mem[addr] <= wdata;     // 쓰기: 해당 주소에 데이터 저장
        else
            rdata <= mem[addr];     // 읽기: 해당 주소 데이터 출력
    end
endmodule

// ============================================================
// 절차형 Testbench — 문제가 될 구조
// ============================================================
module tb_ram_procedural;

    // --------------------------------------------------------
    // 신호 선언: 검증에 필요한 모든 신호를 직접 선언
    // --------------------------------------------------------
    logic clk;                  // 클락
    logic we;                   // 쓰기 활성화
    logic [7:0] addr;           // 주소
    logic [7:0] wdata;          // 쓰기 데이터
    logic [7:0] rdata;          // 읽기 데이터
    logic [7:0] expected_data;  // 예상값 (검증용)
    int   pass_count;           // 테스트 통과 횟수
    int   fail_count;           // 테스트 실패 횟수

    // --------------------------------------------------------
    // DUT 연결
    // --------------------------------------------------------
    ram_dut #(
        .ADDR_WIDTH(8),
        .DATA_WIDTH(8)
    ) dut (
        .clk   (clk),
        .we    (we),
        .addr  (addr),
        .wdata (wdata),
        .rdata (rdata)
    );

    // --------------------------------------------------------
    // 클락 생성: 10ns 주기 (100MHz)
    // --------------------------------------------------------
    initial clk = 0;
    always #5 clk = ~clk;      // 5ns마다 토글 → 10ns 주기

    // --------------------------------------------------------
    // 메인 테스트 로직: 모든 동작이 하나의 initial 블록에
    // 이것이 절차형의 특징 — 순서대로 실행
    // --------------------------------------------------------
    initial begin
        // 초기화
        pass_count = 0;
        fail_count = 0;
        we    = 0;
        addr  = 0;
        wdata = 0;

        $display("=== RAM 절차형 검증 시작 ===");

        // -------- 테스트 1: 단일 쓰기/읽기 --------
        // 주소 0x05에 값 0xAB 쓰기
        @(posedge clk);         // 클락 상승 에지 대기
        we    = 1;              // 쓰기 모드
        addr  = 8'h05;          // 주소 5번
        wdata = 8'hAB;          // 저장할 값: 0xAB
        @(posedge clk);         // 한 클락 후 쓰기 완료

        // 같은 주소에서 읽기
        we    = 0;              // 읽기 모드
        addr  = 8'h05;          // 같은 주소
        @(posedge clk);         // 한 클락 후 읽기 완료
        @(negedge clk);         // 데이터 안정화 대기

        // 검증: 읽은 값이 쓴 값과 같은가?
        expected_data = 8'hAB;
        if (rdata === expected_data) begin
            $display("PASS: addr=0x05, expected=0x%02h, got=0x%02h", expected_data, rdata);
            pass_count++;
        end else begin
            $display("FAIL: addr=0x05, expected=0x%02h, got=0x%02h", expected_data, rdata);
            fail_count++;
        end

        // -------- 테스트 2: 여러 주소 쓰기 --------
        // 문제점: 테스트가 늘어날수록 이 코드가 계속 길어진다!
        @(posedge clk);
        we    = 1;
        addr  = 8'h10;
        wdata = 8'h55;
        @(posedge clk);
        we    = 0;
        addr  = 8'h10;
        @(posedge clk);
        @(negedge clk);

        expected_data = 8'h55;
        if (rdata === expected_data) begin
            $display("PASS: addr=0x10, expected=0x%02h, got=0x%02h", expected_data, rdata);
            pass_count++;
        end else begin
            $display("FAIL: addr=0x10, expected=0x%02h, got=0x%02h", expected_data, rdata);
            fail_count++;
        end

        // -------- 테스트 3: 경계값 (최대 주소) --------
        @(posedge clk);
        we    = 1;
        addr  = 8'hFF;          // 최대 주소 (255)
        wdata = 8'hFF;
        @(posedge clk);
        we    = 0;
        addr  = 8'hFF;
        @(posedge clk);
        @(negedge clk);

        expected_data = 8'hFF;
        if (rdata === expected_data) begin
            $display("PASS: addr=0xFF, expected=0x%02h, got=0x%02h", expected_data, rdata);
            pass_count++;
        end else begin
            $display("FAIL: addr=0xFF, expected=0x%02h, got=0x%02h", expected_data, rdata);
            fail_count++;
        end

        // -------- 결과 출력 --------
        $display("=== 테스트 완료: %0d PASS / %0d FAIL ===", pass_count, fail_count);

        // -------- 코드를 더 추가하려면? --------
        // 문제: 랜덤 테스트를 100번 추가하려면?
        // → 같은 패턴을 100번 복사해야 함 (코드 중복!)
        // 문제: 다른 RAM 크기를 테스트하려면?
        // → 새 testbench를 처음부터 다시 작성해야 함 (재사용 불가!)
        // 이것이 1-2절에서 OOP를 배우는 이유입니다

        #10;
        $finish;                // 시뮬레이션 종료
    end

endmodule
