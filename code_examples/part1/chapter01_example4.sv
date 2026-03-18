// ============================================================
// 파일: chapter01_example4.sv
// 목적: Day 2 예고 — Driver 클래스 뼈대 (스니펫)
//       - 1-4절: 내일 작성할 코드 미리 보기
//       - 상속(Inheritance) 구조 예고
// 도구 호환: Vivado / Questa / VCS
// ============================================================

// ============================================================
// 베이스 Driver 클래스 뼈대 — Day 2에서 완성할 코드
// 지금은 구조만 파악하면 충분합니다
// ============================================================
class BaseDriver;

    // 공통 속성 (모든 드라이버가 공유)
    int          tx_count;      // 드라이빙한 트랜잭션 수
    string       name;          // 드라이버 이름

    function new(string n = "BaseDriver");
        tx_count = 0;
        name     = n;
        $display("[%s] 생성됨", name);
    endfunction

    // Day 2에서 구현할 메서드들 — 지금은 뼈대만
    virtual task drive_one(/* Transaction txn */);
        // TODO Day 2: 실제 신호 구동 로직 작성
        $display("[%s] drive_one() — Day 2에서 구현 예정", name);
    endtask

    // 공통 보고서 (상속 후에도 그대로 사용)
    function void report();
        $display("[%s] 총 %0d개 트랜잭션 처리", name, tx_count);
    endfunction

endclass

// ============================================================
// 파생(Derived) 드라이버 예고 — Day 2에서 상속 학습 후 완성
// ============================================================
class BurstDriver extends BaseDriver;   // BaseDriver를 상속!

    int burst_length;           // 한 번에 몇 개 연속 전송?

    function new(int burst = 4);
        super.new("BurstDriver");   // 부모 생성자 호출
        burst_length = burst;
    endfunction

    // 부모의 drive_one을 오버라이드(재정의)
    virtual task drive_one(/* Transaction txn */);
        // TODO Day 2: burst 방식으로 여러 개 연속 드라이빙
        $display("[BurstDriver] burst_length=%0d로 드라이빙 — Day 2 구현 예정", burst_length);
    endtask

endclass

// ============================================================
// 간단한 실행 테스트
// ============================================================
module tb_day2_preview;

    initial begin
        BaseDriver  base_drv;
        BurstDriver burst_drv;

        $display("=== Day 2 미리보기: Driver 상속 구조 ===");

        // 베이스 드라이버 생성
        base_drv = new("StandardDriver");
        base_drv.drive_one();           // 뼈대 동작 확인
        base_drv.report();

        $display("---");

        // 파생 드라이버 생성
        burst_drv = new(8);             // burst 길이 8로 설정
        burst_drv.drive_one();          // 오버라이드된 메서드 호출
        burst_drv.report();

        $display("");
        $display("Day 2에서 위 뼈대를 채워 실제 RAM을 검증합니다!");
        $finish;
    end

endmodule
