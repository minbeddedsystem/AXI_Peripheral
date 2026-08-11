`timescale 1ns / 1ps

interface gpio_if (
    input logic clk,
    input logic rstn
);
    logic [ 3:0] awaddr;
    logic [ 2:0] awprot;
    logic        awvalid;
    logic        awready;

    logic [31:0] wdata;
    logic [ 3:0] wstrb;
    logic        wvalid;
    logic        wready;

    logic [ 1:0] bresp;
    logic        bvalid;
    logic        bready;

    logic [ 3:0] araddr;
    logic [ 2:0] arprot;
    logic        arvalid;
    logic        arready;

    logic [31:0] rdata;
    logic [ 1:0] rresp;
    logic        rvalid;
    logic        rready;

    clocking driver_cb @(posedge clk);
        default input #1 output #1;
        output awaddr, awprot, awvalid, wdata, wstrb, wvalid, bready;
        output araddr, arprot, arvalid, rready;
        input awready, wready, bresp, bvalid;
        input arready, rdata, rresp, rvalid;
    endclocking

    clocking monitor_cb @(posedge clk);
        default input #1;
        input awaddr, awprot, awvalid, awready;
        input wdata, wstrb, wvalid, wready;
        input bresp, bvalid, bready;
        input araddr, arprot, arvalid, arready;
        input rdata, rresp, rvalid, rready;
    endclocking

    modport driver_mp(clocking driver_cb, input rstn, input clk);
    modport monitor_mp(clocking monitor_cb, input rstn, input clk);
endinterface
