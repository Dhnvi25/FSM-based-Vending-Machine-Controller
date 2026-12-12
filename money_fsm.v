`timescale 1ns/1ps
module money_fsm #(
    parameter integer TIMEOUT_CYCLES = 180 
) (
    input clk, reset, start, cancel,
    input [9:0] price,
    input [7:0] money_in,
    output reg payment_ok, payment_fail,
    output reg [10:0] change
);
    localparam M_IDLE=3'd0, M_COLLECT=3'd1, M_SUCCESS=3'd2,
               M_REFUND=3'd3, M_DONE=3'd4;
    reg [2:0] state;
    reg [10:0] money, return_amount;
    reg [9:0] price_latched;
    integer timer;
    wire [10:0] money_with_input;
    assign money_with_input = money + {3'd0,money_in};

    // Each nonzero money_in sample in M_COLLECT is a NEW payment.
    // Cancellation/timeout takes priority: money_in on that edge is NOT accepted.
    always @(posedge clk or posedge reset) begin
        if (reset) begin
            state <= M_IDLE;
            money <= 0; return_amount <= 0;
            price_latched <= 0; timer <= 0;
        end else begin
            case (state)
                M_IDLE: begin
                    money <= 0; return_amount <= 0; timer <= 0;
                    if (start) begin
                        price_latched <= price;
                        state <= M_COLLECT;
                    end
                end
                M_COLLECT: begin
                    if (cancel || timer >= TIMEOUT_CYCLES-1) begin
                        return_amount <= money;
                        state <= M_REFUND;
                    end else if (money_with_input >= {1'b0,price_latched}) begin
                        money <= money_with_input;
                        return_amount <= money_with_input - {1'b0,price_latched};
                        state <= M_SUCCESS;
                    end else begin
                        money <= money_with_input;
                        timer <= timer + 1;
                    end
                end
                M_SUCCESS, M_REFUND: state <= M_DONE;
                M_DONE: begin
                    money <= 0; timer <= 0;
                    if (!start) state <= M_IDLE;
                end
                default: begin
                    state <= M_IDLE;
                    money <= 0; return_amount <= 0; timer <= 0;
                end
            endcase
        end
    end
    
    // Result and associated amount are valid together for one full cycle.
    always @(*) begin
        payment_ok = 0;
        payment_fail = 0;
        change = 0;
        case (state)
            M_SUCCESS: begin payment_ok = 1; change = return_amount; end
            M_REFUND: begin payment_fail = 1; change = return_amount; end
            default: begin end
        endcase
    end
endmodule
