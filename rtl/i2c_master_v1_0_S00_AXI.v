`timescale 1 ns / 1 ps

module i2c_master_v1_0_S00_AXI #(
    parameter integer C_S_AXI_DATA_WIDTH = 32,
    parameter integer C_S_AXI_ADDR_WIDTH = 4
) (
    output wire       intr_en,
    output wire       cmd_start,
    output wire       cmd_stop,
    output wire       cmd_write,
    output wire       cmd_read,
    output wire [7:0] tx_data,
    output wire [6:0] slave_addr,
    input  wire [7:0] rx_data,
    input  wire       busy,
    input  wire       done,
    input  wire       ack_out,

    input  wire                                S_AXI_ACLK,
    input  wire                                S_AXI_ARESETN,
    input  wire [    C_S_AXI_ADDR_WIDTH-1 : 0] S_AXI_AWADDR,
    input  wire [                       2 : 0] S_AXI_AWPROT,
    input  wire                                S_AXI_AWVALID,
    output wire                                S_AXI_AWREADY,
    input  wire [    C_S_AXI_DATA_WIDTH-1 : 0] S_AXI_WDATA,
    input  wire [(C_S_AXI_DATA_WIDTH/8)-1 : 0] S_AXI_WSTRB,
    input  wire                                S_AXI_WVALID,
    output wire                                S_AXI_WREADY,
    output wire [                       1 : 0] S_AXI_BRESP,
    output wire                                S_AXI_BVALID,
    input  wire                                S_AXI_BREADY,
    input  wire [    C_S_AXI_ADDR_WIDTH-1 : 0] S_AXI_ARADDR,
    input  wire [                       2 : 0] S_AXI_ARPROT,
    input  wire                                S_AXI_ARVALID,
    output wire                                S_AXI_ARREADY,
    output wire [    C_S_AXI_DATA_WIDTH-1 : 0] S_AXI_RDATA,
    output wire [                       1 : 0] S_AXI_RRESP,
    output wire                                S_AXI_RVALID,
    input  wire                                S_AXI_RREADY
);

    reg [C_S_AXI_ADDR_WIDTH-1 : 0] axi_awaddr;
    reg                            axi_awready;
    reg                            axi_wready;
    reg [                   1 : 0] axi_bresp;
    reg                            axi_bvalid;
    reg [C_S_AXI_ADDR_WIDTH-1 : 0] axi_araddr;
    reg                            axi_arready;
    reg [C_S_AXI_DATA_WIDTH-1 : 0] axi_rdata;
    reg [                   1 : 0] axi_rresp;
    reg                            axi_rvalid;

    localparam integer ADDR_LSB = (C_S_AXI_DATA_WIDTH / 32) + 1;
    localparam integer OPT_MEM_ADDR_BITS = 1;

    reg     [C_S_AXI_DATA_WIDTH-1:0] i2c_cr;  // 0x00
    reg     [C_S_AXI_DATA_WIDTH-1:0] i2c_dr;  // 0x04
    reg     [C_S_AXI_DATA_WIDTH-1:0] i2c_addr;  // 0x08

    wire                             slv_reg_rden;
    wire                             slv_reg_wren;

    reg     [C_S_AXI_DATA_WIDTH-1:0] reg_data_out;
    integer                          byte_index;
    reg                              aw_en;

    reg                              cmd_start_r;
    reg                              cmd_stop_r;
    reg                              cmd_write_r;
    reg                              cmd_read_r;

    reg     [                   7:0] i2c_rdr;
    reg                              rx_valid_flag;
    reg                              done_latch;

    assign intr_en    = i2c_cr[0];
    assign cmd_start  = cmd_start_r;
    assign cmd_stop   = cmd_stop_r;
    assign cmd_write  = cmd_write_r;
    assign cmd_read   = cmd_read_r;
    assign tx_data    = i2c_dr[7:0];
    assign slave_addr = i2c_addr[6:0];

    assign S_AXI_AWREADY = axi_awready;
    assign S_AXI_WREADY  = axi_wready;
    assign S_AXI_BRESP   = axi_bresp;
    assign S_AXI_BVALID  = axi_bvalid;
    assign S_AXI_ARREADY = axi_arready;
    assign S_AXI_RDATA   = axi_rdata;
    assign S_AXI_RRESP   = axi_rresp;
    assign S_AXI_RVALID  = axi_rvalid;


    always @(posedge S_AXI_ACLK) begin
        if (S_AXI_ARESETN == 1'b0) begin
            axi_awready <= 1'b0;
            aw_en       <= 1'b1;
        end else begin
            if (~axi_awready && S_AXI_AWVALID && S_AXI_WVALID && aw_en) begin
                axi_awready <= 1'b1;
                aw_en       <= 1'b0;
            end else if (S_AXI_BREADY && axi_bvalid) begin
                aw_en       <= 1'b1;
                axi_awready <= 1'b0;
            end else begin
                axi_awready <= 1'b0;
            end
        end
    end

    always @(posedge S_AXI_ACLK) begin
        if (S_AXI_ARESETN == 1'b0) axi_awaddr <= 0;
        else if (~axi_awready && S_AXI_AWVALID && S_AXI_WVALID && aw_en)
            axi_awaddr <= S_AXI_AWADDR;
    end

    always @(posedge S_AXI_ACLK) begin
        if (S_AXI_ARESETN == 1'b0) axi_wready <= 1'b0;
        else begin
            if (~axi_wready && S_AXI_WVALID && S_AXI_AWVALID && aw_en)
                axi_wready <= 1'b1;
            else axi_wready <= 1'b0;
        end
    end

    assign slv_reg_wren = axi_wready && S_AXI_WVALID && axi_awready && S_AXI_AWVALID;

    always @(posedge S_AXI_ACLK) begin
        if (S_AXI_ARESETN == 1'b0) begin
            i2c_cr      <= 0;
            i2c_dr      <= 0;
            i2c_addr    <= 0;
            cmd_start_r <= 1'b0;
            cmd_stop_r  <= 1'b0;
            cmd_write_r <= 1'b0;
            cmd_read_r  <= 1'b0;
        end else begin
            cmd_start_r <= 1'b0;
            cmd_stop_r  <= 1'b0;
            cmd_write_r <= 1'b0;
            cmd_read_r  <= 1'b0;

            if (slv_reg_wren) begin
                case (axi_awaddr[ADDR_LSB+OPT_MEM_ADDR_BITS:ADDR_LSB])
                    2'h0: begin
                        for (
                            byte_index = 0;
                            byte_index <= (C_S_AXI_DATA_WIDTH / 8) - 1;
                            byte_index = byte_index + 1
                        ) begin
                            if (S_AXI_WSTRB[byte_index] == 1)
                                i2c_cr[(byte_index*8) +: 8]
                                    <= S_AXI_WDATA[(byte_index*8) +: 8];
                        end
                        if (S_AXI_WSTRB[0]) begin
                            cmd_start_r <= S_AXI_WDATA[1];
                            cmd_stop_r  <= S_AXI_WDATA[2];
                            cmd_write_r <= S_AXI_WDATA[3];
                            cmd_read_r  <= S_AXI_WDATA[4];
                        end
                    end
                    2'h1: begin
                        for (
                            byte_index = 0;
                            byte_index <= (C_S_AXI_DATA_WIDTH / 8) - 1;
                            byte_index = byte_index + 1
                        ) begin
                            if (S_AXI_WSTRB[byte_index] == 1)
                                i2c_dr[(byte_index*8) +: 8]
                                    <= S_AXI_WDATA[(byte_index*8) +: 8];
                        end
                    end
                    2'h2: begin
                        for (
                            byte_index = 0;
                            byte_index <= (C_S_AXI_DATA_WIDTH / 8) - 1;
                            byte_index = byte_index + 1
                        ) begin
                            if (S_AXI_WSTRB[byte_index] == 1)
                                i2c_addr[(byte_index*8) +: 8]
                                    <= S_AXI_WDATA[(byte_index*8) +: 8];
                        end
                    end
                    default: ;
                endcase
            end
        end
    end

    always @(posedge S_AXI_ACLK) begin
        if (S_AXI_ARESETN == 1'b0) begin
            done_latch <= 1'b0;
        end else begin
            if (done) done_latch <= 1'b1;
            // SR read 시 클리어
            if (slv_reg_rden &&
            axi_araddr[ADDR_LSB+OPT_MEM_ADDR_BITS:ADDR_LSB] == 2'h3)
                done_latch <= 1'b0;
        end
    end

    always @(posedge S_AXI_ACLK) begin
        if (S_AXI_ARESETN == 1'b0) begin
            i2c_rdr       <= 8'h00;
            rx_valid_flag <= 1'b0;
        end else begin
            if (done) begin
                i2c_rdr       <= rx_data;
                rx_valid_flag <= 1'b1;
            end
            if (slv_reg_rden &&
                axi_araddr[ADDR_LSB+OPT_MEM_ADDR_BITS:ADDR_LSB] == 2'h3) begin
                rx_valid_flag <= 1'b0;
            end
        end
    end

    always @(posedge S_AXI_ACLK) begin
        if (S_AXI_ARESETN == 1'b0) begin
            axi_bvalid <= 0;
            axi_bresp  <= 2'b0;
        end else begin
            if (axi_awready && S_AXI_AWVALID && ~axi_bvalid &&
                axi_wready  && S_AXI_WVALID) begin
                axi_bvalid <= 1'b1;
                axi_bresp  <= 2'b0;
            end else if (S_AXI_BREADY && axi_bvalid) begin
                axi_bvalid <= 1'b0;
            end
        end
    end

    always @(posedge S_AXI_ACLK) begin
        if (S_AXI_ARESETN == 1'b0) begin
            axi_arready <= 1'b0;
            axi_araddr  <= 32'b0;
        end else begin
            if (~axi_arready && S_AXI_ARVALID) begin
                axi_arready <= 1'b1;
                axi_araddr  <= S_AXI_ARADDR;
            end else begin
                axi_arready <= 1'b0;
            end
        end
    end

    always @(posedge S_AXI_ACLK) begin
        if (S_AXI_ARESETN == 1'b0) begin
            axi_rvalid <= 0;
            axi_rresp  <= 0;
        end else begin
            if (axi_arready && S_AXI_ARVALID && ~axi_rvalid) begin
                axi_rvalid <= 1'b1;
                axi_rresp  <= 2'b0;
            end else if (axi_rvalid && S_AXI_RREADY) begin
                axi_rvalid <= 1'b0;
            end
        end
    end

    assign slv_reg_rden = axi_arready & S_AXI_ARVALID & ~axi_rvalid;


    always @(*) begin
        case (axi_araddr[ADDR_LSB+OPT_MEM_ADDR_BITS:ADDR_LSB])
            2'h0: reg_data_out = i2c_cr;
            2'h1: reg_data_out = {24'b0, i2c_rdr};
            2'h2: reg_data_out = i2c_addr;
            2'h3: reg_data_out = {29'b0, ack_out, done_latch, busy};
            default: reg_data_out = 0;
        endcase
    end

    always @(posedge S_AXI_ACLK) begin
        if (S_AXI_ARESETN == 1'b0) axi_rdata <= 0;
        else if (slv_reg_rden) axi_rdata <= reg_data_out;
    end

endmodule
