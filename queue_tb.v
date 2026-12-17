
`timescale 1ns/1ps

module queue_tb;

    reg clk;
    reg reset;
    reg take_number;
    reg next_number;

    wire [6:0] last_tens_seg;
    wire [6:0] last_ones_seg;
    wire [6:0] serving_tens_seg;
    wire [6:0] serving_ones_seg;
    wire [1:0] state;

    integer i;
    integer test_count;
    integer covered_states;
    integer covered_transitions;

    reg [3:0] state_coverage;
    reg [15:0] transition_coverage;
    reg [1:0] previous_state;

    queue_top uut (
        .clk(clk),
        .reset(reset),
        .take_number(take_number),
        .next_number(next_number),
        .last_tens_seg(last_tens_seg),
        .last_ones_seg(last_ones_seg),
        .serving_tens_seg(serving_tens_seg),
        .serving_ones_seg(serving_ones_seg),
        .state(state)
    );

    always #5 clk = ~clk;

    // FSM STATE AND TRANSITION MONITOR
    always @(posedge clk) begin
        if (reset) begin
            previous_state = 2'b00;
        end else begin
            state_coverage[state] = 1'b1;
            transition_coverage[{previous_state, state}] = 1'b1;
            previous_state = state;
        end
    end

    task press_take;
    begin
        @(negedge clk);
        take_number = 1;
        @(negedge clk);
        take_number = 0;
        @(negedge clk);
    end
    endtask

    task press_next;
    begin
        @(negedge clk);
        next_number = 1;
        @(negedge clk);
        next_number = 0;
        @(negedge clk);
    end
    endtask

    initial begin

        $dumpfile("Digital_Queue/simulation/queue.vcd");
        $dumpvars(0, queue_tb);

        clk = 0;
        reset = 1;
        take_number = 0;
        next_number = 0;

        test_count = 0;
        state_coverage = 4'b0000;
        transition_coverage = 16'b0;
        previous_state = 2'b00;

        $display("==================================");
        $display(" DIGITAL QUEUE FSM VERIFICATION");
        $display("==================================");

        // TEST 1: RESET
        repeat (2) @(negedge clk);
        reset = 0;
        @(negedge clk);

        if (uut.last_number !== 7'd0 ||
            uut.now_serving !== 7'd0)
            $fatal(1, "FAIL: Reset");

        test_count = test_count + 1;
        $display("PASS 1: Reset berhasil");

        // TEST 2: NEXT SAAT ANTREAN KOSONG
        press_next();

        if (uut.now_serving !== 7'd0)
            $fatal(1, "FAIL: NEXT saat antrean kosong");

        test_count = test_count + 1;
        $display("PASS 2: NEXT saat antrean kosong");

        // TEST 3: TOMBOL TAKE DITAHAN
        @(negedge clk);
        take_number = 1;
        repeat (3) @(negedge clk);
        take_number = 0;
        @(negedge clk);

        if (uut.last_number !== 7'd1)
            $fatal(1, "FAIL: Tombol TAKE ditahan");

        test_count = test_count + 1;
        $display("PASS 3: Tombol TAKE dihitung sekali");

        // TEST 4: TAKE NUMBER
        press_take();

        if (uut.last_number !== 7'd2)
            $fatal(1, "FAIL: TAKE NUMBER");

        test_count = test_count + 1;
        $display("PASS 4: TAKE NUMBER");

        // TEST 5: NEXT NUMBER
        press_next();

        if (uut.now_serving !== 7'd1)
            $fatal(1, "FAIL: NEXT NUMBER");

        test_count = test_count + 1;
        $display("PASS 5: NEXT NUMBER");

        // TEST 6: SEMUA ANTREAN DIPANGGIL
        press_next();

        if (uut.now_serving !== 7'd2)
            $fatal(1, "FAIL: Semua antrean dipanggil");

        test_count = test_count + 1;
        $display("PASS 6: Semua antrean dipanggil");

        // TEST 7: NEXT MELEBIHI ANTREAN
        press_next();

        if (uut.now_serving !== 7'd2)
            $fatal(1, "FAIL: NEXT melebihi antrean");

        test_count = test_count + 1;
        $display("PASS 7: NEXT tidak melebihi antrean");

        // TEST 8: KAPASITAS MAKSIMUM
        for (i = 0; i < 97; i = i + 1)
            press_take();

        if (uut.last_number !== 7'd99)
            $fatal(1, "FAIL: Kapasitas maksimum");

        test_count = test_count + 1;
        $display("PASS 8: Kapasitas mencapai 99");

        // TEST 9: TAKE SAAT PENUH
        press_take();

        if (uut.last_number !== 7'd99)
            $fatal(1, "FAIL: Nomor melebihi 99");

        test_count = test_count + 1;
        $display("PASS 9: Nomor tidak melebihi 99");

        // TEST 10: PANGGIL SELURUH ANTREAN
        for (i = 0; i < 97; i = i + 1)
            press_next();

        if (uut.now_serving !== 7'd99)
            $fatal(1, "FAIL: Penyelesaian antrean");

        test_count = test_count + 1;
        $display("PASS 10: Seluruh antrean dipanggil");

        // TEST 11: NEXT SETELAH ANTREAN SELESAI
        press_next();

        if (uut.now_serving !== 7'd99)
            $fatal(1, "FAIL: NEXT setelah antrean selesai");

        test_count = test_count + 1;
        $display("PASS 11: Tidak ada pemanggilan berlebih");

        // FSM COVERAGE REPORT
        @(negedge clk);

        covered_states = 0;
        covered_transitions = 0;

        for (i = 0; i < 4; i = i + 1)
            if (state_coverage[i])
                covered_states = covered_states + 1;

        // Hitung hanya 11 transisi yang dirancang
        if (transition_coverage[0])
            covered_transitions = covered_transitions + 1;

        if (transition_coverage[1])
            covered_transitions = covered_transitions + 1;

        if (transition_coverage[3])
            covered_transitions = covered_transitions + 1;

        if (transition_coverage[5])
            covered_transitions = covered_transitions + 1;

        if (transition_coverage[6])
            covered_transitions = covered_transitions + 1;

        if (transition_coverage[7])
            covered_transitions = covered_transitions + 1;

        if (transition_coverage[8])
            covered_transitions = covered_transitions + 1;

        if (transition_coverage[9])
            covered_transitions = covered_transitions + 1;

        if (transition_coverage[12])
            covered_transitions = covered_transitions + 1;

        if (transition_coverage[14])
            covered_transitions = covered_transitions + 1;

        if (transition_coverage[15])
            covered_transitions = covered_transitions + 1;

        $display("");
        $display("==================================");
        $display("       FSM COVERAGE REPORT");
        $display("==================================");

        $display("IDLE    : %s",
            state_coverage[0] ? "COVERED" : "NOT COVERED");

        $display("WAITING : %s",
            state_coverage[1] ? "COVERED" : "NOT COVERED");

        $display("SERVING : %s",
            state_coverage[2] ? "COVERED" : "NOT COVERED");

        $display("FULL    : %s",
            state_coverage[3] ? "COVERED" : "NOT COVERED");

        $display("----------------------------------");
        $display("State coverage: %0d/4", covered_states);

        $display("----------------------------------");
        $display("TRANSITION COVERAGE");

        $display("IDLE -> IDLE       : %b", transition_coverage[0]);
        $display("IDLE -> WAITING    : %b", transition_coverage[1]);
        $display("IDLE -> FULL       : %b", transition_coverage[3]);

        $display("WAITING -> WAITING : %b", transition_coverage[5]);
        $display("WAITING -> SERVING : %b", transition_coverage[6]);
        $display("WAITING -> FULL    : %b", transition_coverage[7]);

        $display("SERVING -> IDLE    : %b", transition_coverage[8]);
        $display("SERVING -> WAITING : %b", transition_coverage[9]);

        $display("FULL -> IDLE       : %b", transition_coverage[12]);
        $display("FULL -> SERVING    : %b", transition_coverage[14]);
        $display("FULL -> FULL       : %b", transition_coverage[15]);

        $display("----------------------------------");
        $display("Valid transition coverage: %0d/11",
                 covered_transitions);

        $display("Functional tests passed: %0d/11", test_count);

        $display("==================================");

        if (state_coverage !== 4'b1111)
            $fatal(1, "FAIL: FSM state coverage belum lengkap");

        $display("ALL FSM STATES COVERED");
        $display("ALL TESTS PASSED");

        #20;
        $finish;

    end

endmodule
