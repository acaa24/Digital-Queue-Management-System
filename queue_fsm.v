
module queue_fsm (
    input wire clk,
    input wire reset,
    input wire take_number,
    input wire next_number,
    input wire queue_empty,
    input wire queue_full,
    output reg [1:0] state
);

    localparam IDLE    = 2'b00;
    localparam WAITING = 2'b01;
    localparam SERVING = 2'b10;
    localparam FULL    = 2'b11;

    always @(posedge clk or posedge reset) begin
        if (reset) begin
            state <= IDLE;
        end else begin
            case (state)

                IDLE: begin
                    if (queue_full)
                        state <= FULL;
                    else if (take_number)
                        state <= WAITING;
                    else
                        state <= IDLE;
                end

                WAITING: begin
                    if (queue_full)
                        state <= FULL;
                    else if (next_number)
                        state <= SERVING;
                    else
                        state <= WAITING;
                end

                SERVING: begin
                    if (queue_empty)
                        state <= IDLE;
                    else
                        state <= WAITING;
                end

                FULL: begin
                    if (queue_empty)
                        state <= IDLE;
                    else if (next_number)
                        state <= SERVING;
                    else
                        state <= FULL;
                end

                default: state <= IDLE;

            endcase
        end
    end

endmodule
