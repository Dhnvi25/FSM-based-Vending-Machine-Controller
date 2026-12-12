`timescale 1ns/1ps
module main #(parameter integer TIMEOUT_CYCLES = 180) (
    input clk, reset, start, confirm, cancel,
    input [3:0] qty_A, qty_B, qty_C,
    input [7:0] money_in,
    output product_valid, product_unavailable, dispense,
    output payment_ok, payment_fail,
    output [9:0] total_price,
    output [10:0] change
);
    localparam S_IDLE=3'd0, S_PRODUCT=3'd1, S_WAIT_PAY=3'd2,
               S_COMPLETE=3'd3, S_REARM=3'd4;
    reg [2:0] state, next_state;
    reg product_start, money_start;

    always @(posedge clk or posedge reset)
        if (reset) state <= S_IDLE;
        else state <= next_state;

    always @(*) begin
        next_state = state;
        product_start = 1'b0;
        money_start = 1'b0;
        case (state)
            S_IDLE: if (start) begin
                product_start = 1'b1;
                next_state = S_PRODUCT;
            end
            S_PRODUCT: begin
                if (product_unavailable) next_state = S_REARM;
                else if (product_valid) begin
                    money_start = 1'b1; // One-cycle launch pulse
                    next_state = S_WAIT_PAY;
                end
            end
            S_WAIT_PAY: begin
                if (payment_fail) next_state = S_REARM;
                else if (payment_ok) next_state = S_COMPLETE;
            end
            
            S_COMPLETE: if (dispense) next_state = S_REARM;
            S_REARM: if (!start) next_state = S_IDLE;
            default: next_state = S_IDLE;
        endcase
    end

    product_fsm PFSM (
        .clk(clk), .reset(reset), .start(product_start), .confirm(confirm),
        .payment_ok(payment_ok), .payment_fail(payment_fail),
        .qty_A(qty_A), .qty_B(qty_B), .qty_C(qty_C),
        .product_valid(product_valid), .product_unavailable(product_unavailable),
        .dispense(dispense), .total_price(total_price)
    );
    money_fsm #(.TIMEOUT_CYCLES(TIMEOUT_CYCLES)) MFSM (
        .clk(clk), .reset(reset), .start(money_start), .cancel(cancel),
        .price(total_price), .money_in(money_in),
        .payment_ok(payment_ok), .payment_fail(payment_fail), .change(change)
    );
endmodule
