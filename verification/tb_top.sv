`timescale 1ns / 1ps

module tb_top;
    import uvm_pkg::*;
    `include "uvm_macros.svh"

    `include "gpio_transaction.sv"
    `include "gpio_sequence.sv"
    `include "gpio_driver.sv"
    `include "gpio_monitor.sv"
    `include "gpio_scoreboard.sv"
    `include "gpio_coverage.sv"
    `include "gpio_agent.sv"
    `include "gpio_env.sv"
    `include "gpio_test.sv"

    logic clk, rstn;

    gpio_if dut_if (.clk(clk), .rstn(rstn));

    myip_v1_0 u_dut (
        .s00_axi_aclk    (clk),
        .s00_axi_aresetn (rstn),
        .s00_axi_awaddr  (dut_if.awaddr),
        .s00_axi_awprot  (dut_if.awprot),
        .s00_axi_awvalid (dut_if.awvalid),
        .s00_axi_awready (dut_if.awready),
        .s00_axi_wdata   (dut_if.wdata),
        .s00_axi_wstrb   (dut_if.wstrb),
        .s00_axi_wvalid  (dut_if.wvalid),
        .s00_axi_wready  (dut_if.wready),
        .s00_axi_bresp   (dut_if.bresp),
        .s00_axi_bvalid  (dut_if.bvalid),
        .s00_axi_bready  (dut_if.bready),
        .s00_axi_araddr  (dut_if.araddr),
        .s00_axi_arprot  (dut_if.arprot),
        .s00_axi_arvalid (dut_if.arvalid),
        .s00_axi_arready (dut_if.arready),
        .s00_axi_rdata   (dut_if.rdata),
        .s00_axi_rresp   (dut_if.rresp),
        .s00_axi_rvalid  (dut_if.rvalid),
        .s00_axi_rready  (dut_if.rready)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    initial begin
        rstn = 0;
        repeat(5) @(posedge clk);
        rstn = 1;
    end

    initial begin
        uvm_config_db #(virtual gpio_if)::set(null, "uvm_test_top.*", "vif", dut_if);
        run_test();
    end

    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0, tb_top);
    end
endmodule
