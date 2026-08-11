`timescale 1ns / 1ps

module I2C_Master_top (
    input  wire       clk,
    input  wire       reset,
    input  wire       cmd_start,
    input  wire       cmd_write,
    input  wire       cmd_read,
    input  wire       cmd_stop,
    input  wire [7:0] tx_data,
    output wire [7:0] rx_data,
    input  wire       ack_in,
    output wire       ack_out,
    output wire       busy,
    output wire       done,
    output wire       scl,
    inout  wire       sda
);
    wire sda_o, sda_i;

    assign sda_i = sda;
    assign sda   = sda_o ? 1'bz : 1'b0;

    I2C_Master U_I2C_MASTER (
        .clk      (clk),
        .reset    (reset),
        .cmd_start(cmd_start),
        .cmd_write(cmd_write),
        .cmd_read (cmd_read),
        .cmd_stop (cmd_stop),
        .tx_data  (tx_data),
        .rx_data  (rx_data),
        .ack_in   (ack_in),
        .ack_out  (ack_out),
        .busy     (busy),
        .done     (done),
        .scl      (scl),
        .sda_o    (sda_o),
        .sda_i    (sda_i)
    );
endmodule


module I2C_Master (
    input  wire       clk,
    input  wire       reset,
    input  wire       cmd_start,
    input  wire       cmd_write,
    input  wire       cmd_read,
    input  wire       cmd_stop,
    input  wire [7:0] tx_data,
    output reg  [7:0] rx_data,
    input  wire       ack_in,
    output reg        ack_out,
    output wire       busy,
    output reg        done,
    output wire       scl,
    output wire       sda_o,
    input  wire       sda_i
);

    localparam IDLE = 3'b000;
    localparam START = 3'b001;
    localparam WAIT_CMD = 3'b010;
    localparam DATA = 3'b011;
    localparam DATA_ACK = 3'b100;
    localparam STOP = 3'b101;

    reg [2:0] state;

    reg [7:0] div_cnt;
    reg       qtr_tick;
    reg       scl_r;
    reg       sda_r;
    reg [1:0] step;
    reg [7:0] tx_shift_reg;
    reg [7:0] rx_shift_reg;
    reg [2:0] bit_cnt;
    reg       is_read;
    reg       ack_in_r;

    assign scl   = scl_r;
    assign sda_o = sda_r;
    assign busy  = (state != IDLE);

    always @(posedge clk or posedge reset) begin
        if (reset) begin
            div_cnt  <= 0;
            qtr_tick <= 1'b0;
        end else begin
            if (div_cnt == 250 - 1) begin
                div_cnt  <= 0;
                qtr_tick <= 1'b1;
            end else begin
                div_cnt  <= div_cnt + 1;
                qtr_tick <= 1'b0;
            end
        end
    end

    always @(posedge clk or posedge reset) begin
        if (reset) begin
            state        <= IDLE;
            scl_r        <= 1'b1;
            sda_r        <= 1'b1;
            step         <= 0;
            done         <= 1'b0;
            tx_shift_reg <= 0;
            rx_shift_reg <= 0;
            is_read      <= 1'b0;
            bit_cnt      <= 0;
            ack_in_r     <= 1'b1;
            rx_data      <= 8'h00;
            ack_out      <= 1'b0;
        end else begin
            done <= 1'b0;
            case (state)
                IDLE: begin
                    scl_r <= 1'b1;
                    sda_r <= 1'b1;
                    if (cmd_start) begin
                        state <= START;
                        step  <= 0;
                    end
                end

                START: begin
                    if (qtr_tick) begin
                        case (step)
                            2'd0: begin
                                sda_r <= 1'b1;
                                scl_r <= 1'b1;
                                step  <= 2'd1;
                            end
                            2'd1: begin
                                sda_r <= 1'b0;
                                scl_r <= 1'b1;
                                step  <= 2'd2;
                            end
                            2'd2: begin
                                sda_r <= 1'b0;
                                scl_r <= 1'b0;
                                step  <= 2'd3;
                            end
                            2'd3: begin
                                sda_r <= 1'b0;
                                scl_r <= 1'b0;
                                step  <= 2'd0;
                                done  <= 1'b1;
                                state <= WAIT_CMD;
                            end
                            default: step <= 2'd0;
                        endcase
                    end
                end

                WAIT_CMD: begin
                    if (cmd_write) begin
                        tx_shift_reg <= tx_data;
                        bit_cnt      <= 0;
                        is_read      <= 1'b0;
                        state        <= DATA;
                    end else if (cmd_read) begin
                        rx_shift_reg <= 0;
                        bit_cnt      <= 0;
                        is_read      <= 1'b1;
                        ack_in_r     <= ack_in;
                        state        <= DATA;
                    end else if (cmd_stop) begin
                        state <= STOP;
                    end else if (cmd_start) begin
                        state <= START;
                    end
                end

                DATA: begin
                    if (qtr_tick) begin
                        case (step)
                            2'd0: begin
                                step  <= 2'd1;
                                scl_r <= 1'b0;
                                sda_r <= is_read ? 1'b1 : tx_shift_reg[7];
                            end
                            2'd1: begin
                                step  <= 2'd2;
                                scl_r <= 1'b1;
                            end
                            2'd2: begin
                                step  <= 2'd3;
                                scl_r <= 1'b1;
                                if (is_read)
                                    rx_shift_reg <= {rx_shift_reg[6:0], sda_i};
                            end
                            2'd3: begin
                                step  <= 2'd0;
                                scl_r <= 1'b0;
                                if (!is_read)
                                    tx_shift_reg <= {tx_shift_reg[6:0], 1'b0};
                                if (bit_cnt == 7) state <= DATA_ACK;
                                else bit_cnt <= bit_cnt + 1;
                            end
                            default: step <= 2'd0;
                        endcase
                    end
                end

                DATA_ACK: begin
                    if (qtr_tick) begin
                        case (step)
                            2'd0: begin
                                step  <= 2'd1;
                                scl_r <= 1'b0;
                                sda_r <= is_read ? ack_in_r : 1'b1;
                            end
                            2'd1: begin
                                step  <= 2'd2;
                                scl_r <= 1'b1;
                            end
                            2'd2: begin
                                step  <= 2'd3;
                                scl_r <= 1'b1;
                                if (!is_read) ack_out <= sda_i;
                                else rx_data <= rx_shift_reg;
                            end
                            2'd3: begin
                                step  <= 2'd0;
                                scl_r <= 1'b0;
                                done  <= 1'b1;
                                state <= WAIT_CMD;
                            end
                            default: step <= 2'd0;
                        endcase
                    end
                end

                STOP: begin
                    if (qtr_tick) begin
                        case (step)
                            2'd0: begin
                                sda_r <= 1'b0;
                                scl_r <= 1'b0;
                                step  <= 2'd1;
                            end
                            2'd1: begin
                                sda_r <= 1'b0;
                                scl_r <= 1'b1;
                                step  <= 2'd2;
                            end
                            2'd2: begin
                                sda_r <= 1'b1;
                                scl_r <= 1'b1;
                                step  <= 2'd3;
                            end
                            2'd3: begin
                                sda_r <= 1'b1;
                                scl_r <= 1'b1;
                                step  <= 2'd0;
                                done  <= 1'b1;
                                state <= IDLE;
                            end
                            default: step <= 2'd0;
                        endcase
                    end
                end

                default: state <= IDLE;
            endcase
        end
    end

endmodule
