
module queue_top (
    input wire clk,
    input wire reset,
    input wire take_number,
    input wire next_number,

    output wire [6:0] last_tens_seg,
    output wire [6:0] last_ones_seg,
    output wire [6:0] serving_tens_seg,
    output wire [6:0] serving_ones_seg,

    output wire [1:0] state
);

    reg [6:0] last_number;
    reg [6:0] now_serving;

    reg take_prev;
    reg next_prev;

    wire take_pulse;
    wire next_pulse;

    assign take_pulse = take_number & ~take_prev;
    assign next_pulse = next_number & ~next_prev;

    wire queue_empty;
    wire queue_full;

    assign queue_empty = (now_serving == last_number);
    assign queue_full  = (last_number == 7'd99);

    // Button edge detection
    always @(posedge clk or posedge reset) begin
        if (reset) begin
            take_prev <= 1'b0;
            next_prev <= 1'b0;
        end else begin
            take_prev <= take_number;
            next_prev <= next_number;
        end
    end

    // Queue counter
    always @(posedge clk or posedge reset) begin
        if (reset) begin
            last_number <= 7'd0;
            now_serving <= 7'd0;
        end else begin
            if (take_pulse && !queue_full)
                last_number <= last_number + 1'b1;

            if (next_pulse && !queue_empty)
                now_serving <= now_serving + 1'b1;
        end
    end

    // FSM controller
    queue_fsm control_unit (
        .clk(clk),
        .reset(reset),
        .take_number(take_pulse),
        .next_number(next_pulse),
        .queue_empty(queue_empty),
        .queue_full(queue_full),
        .state(state)
    );

    // BCD conversion
    wire [3:0] last_tens;
    wire [3:0] last_ones;
    wire [3:0] serving_tens;
    wire [3:0] serving_ones;

    assign last_tens = last_number / 7'd10;
    assign last_ones = last_number % 7'd10;

    assign serving_tens = now_serving / 7'd10;
    assign serving_ones = now_serving % 7'd10;

    // Seven-segment displays
    seven_segment display1 (
        .digit(last_tens),
        .seg(last_tens_seg)
    );

    seven_segment display2 (
        .digit(last_ones),
        .seg(last_ones_seg)
    );

    seven_segment display3 (
        .digit(serving_tens),
        .seg(serving_tens_seg)
    );

    seven_segment display4 (
        .digit(serving_ones),
        .seg(serving_ones_seg)
    );

endmodule
