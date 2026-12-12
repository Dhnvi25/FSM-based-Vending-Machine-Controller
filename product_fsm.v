`timescale 1ns/1ps
module product_fsm (
    input clk, reset, start, confirm, payment_ok, payment_fail,
    input [3:0] qty_A, qty_B, qty_C,
    output reg product_valid, product_unavailable, dispense,
    output [9:0] total_price
);
    reg [3:0] stock_A, stock_B, stock_C;
    reg [3:0] selected_A, selected_B, selected_C;
    reg [9:0] price_reg;
    assign total_price = price_reg;
    localparam P_IDLE=3'd0, P_SELECT=3'd1, P_VALIDATE=3'd2,
               P_WAIT_MONEY=3'd3, P_DISPENSE=3'd4, P_RESET=3'd5;
    reg [2:0] state, next_state;
    wire invalid_order;
    assign invalid_order = (selected_A > stock_A) ||
                           (selected_B > stock_B) ||
                           (selected_C > stock_C) ||
                           ((selected_A == 0) && (selected_B == 0) &&
                            (selected_C == 0));

    always @(posedge clk or posedge reset) begin
        if (reset) begin
            state <= P_IDLE;
            stock_A <= 4'd10; stock_B <= 4'd10; stock_C <= 4'd10;
            selected_A <= 0; selected_B <= 0; selected_C <= 0;
            price_reg <= 0;
        end else begin
            state <= next_state;
            if (state == P_SELECT && confirm) begin
                selected_A <= qty_A;
                selected_B <= qty_B;
                selected_C <= qty_C;
            end
            if (state == P_VALIDATE && !invalid_order)
                price_reg <= ({6'd0,selected_A} * 10'd5) +
                             ({6'd0,selected_B} * 10'd10) +
                             ({6'd0,selected_C} * 10'd20);
            // dispense is a one-cycle command, assumed to be accepted.
            if (state == P_DISPENSE) begin
                stock_A <= stock_A - selected_A;
                stock_B <= stock_B - selected_B;
                stock_C <= stock_C - selected_C;
            end
            if (state == P_RESET) begin
                price_reg <= 0;
                selected_A <= 0; selected_B <= 0; selected_C <= 0;
            end
        end
    end
    
    // Decode outputs separately from next-state logic.
    always @(*) begin
        product_valid = (state == P_WAIT_MONEY);
        product_unavailable = (state == P_VALIDATE) && invalid_order;
        dispense = (state == P_DISPENSE);
    end
    always @(*) begin
        next_state = state;
        case (state)
            P_IDLE: if (start) next_state = P_SELECT;
            P_SELECT: if (confirm) next_state = P_VALIDATE;
            P_VALIDATE: begin
                if (invalid_order) begin
                    next_state = P_RESET;
                end else next_state = P_WAIT_MONEY;
            end
            P_WAIT_MONEY: begin
                if (payment_fail) next_state = P_RESET;
                else if (payment_ok) next_state = P_DISPENSE;
            end
            P_DISPENSE: begin
                next_state = P_RESET;
            end
            P_RESET: next_state = P_IDLE;
            default: next_state = P_RESET;
        endcase
    end
endmodule
