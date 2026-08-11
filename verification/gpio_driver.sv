`timescale 1ns / 1ps

class gpio_driver extends uvm_driver #(gpio_transaction);
    `uvm_component_utils(gpio_driver)

    virtual gpio_if vif;

    function new(string name = "gpio_driver", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if (!uvm_config_db#(virtual gpio_if)::get(this, "", "vif", vif))
            `uvm_fatal("DRV", "Cannot get virtual interface")
    endfunction

    task run_phase(uvm_phase phase);
        gpio_transaction tr;
        vif.driver_cb.awvalid <= 0;
        vif.driver_cb.wvalid  <= 0;
        vif.driver_cb.bready  <= 0;
        vif.driver_cb.arvalid <= 0;
        vif.driver_cb.rready  <= 0;
        vif.driver_cb.wstrb   <= 4'hF;
        vif.driver_cb.awprot  <= 0;
        vif.driver_cb.arprot  <= 0;

        @(posedge vif.clk iff vif.rstn);

        forever begin
            seq_item_port.get_next_item(tr);
            if (tr.write) drive_write(tr);
            else drive_read(tr);
            seq_item_port.item_done();
        end
    endtask

    task drive_write(gpio_transaction tr);
        @(vif.driver_cb);
        vif.driver_cb.awaddr  <= tr.addr;
        vif.driver_cb.awvalid <= 1'b1;
        vif.driver_cb.wdata   <= tr.wdata;
        vif.driver_cb.wstrb   <= tr.wstrb;
        vif.driver_cb.wvalid  <= 1'b1;

        @(vif.driver_cb iff (vif.driver_cb.awready && vif.driver_cb.wready));
        vif.driver_cb.awvalid <= 1'b0;
        vif.driver_cb.wvalid  <= 1'b0;

        vif.driver_cb.bready  <= 1'b1;
        @(vif.driver_cb iff vif.driver_cb.bvalid);
        vif.driver_cb.bready <= 1'b0;

        repeat (2) @(vif.driver_cb);
    endtask

    task drive_read(gpio_transaction tr);
        @(vif.driver_cb);
        vif.driver_cb.araddr  <= tr.addr;
        vif.driver_cb.arvalid <= 1'b1;

        @(vif.driver_cb iff vif.driver_cb.arready);
        vif.driver_cb.arvalid <= 1'b0;

        vif.driver_cb.rready  <= 1'b1;
        @(vif.driver_cb iff vif.driver_cb.rvalid);
        tr.rdata = vif.driver_cb.rdata;
        vif.driver_cb.rready <= 1'b0;

        repeat (2) @(vif.driver_cb);
    endtask
endclass
