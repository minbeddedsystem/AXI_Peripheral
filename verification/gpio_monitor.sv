`timescale 1ns / 1ps

class gpio_monitor extends uvm_monitor;
    `uvm_component_utils(gpio_monitor)

    virtual gpio_if vif;
    uvm_analysis_port #(gpio_transaction) ap;

    function new(string name = "gpio_monitor", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        ap = new("ap", this);
        if (!uvm_config_db#(virtual gpio_if)::get(this, "", "vif", vif))
            `uvm_fatal("MON", "Cannot get virtual interface")
    endfunction

    task run_phase(uvm_phase phase);
        @(posedge vif.clk iff vif.rstn);
        fork
            monitor_write();
            monitor_read();
        join
    endtask

    task monitor_write();
        gpio_transaction tr;
        forever begin
            @(vif.monitor_cb iff (vif.monitor_cb.awvalid && vif.monitor_cb.wvalid));
            tr = gpio_transaction::type_id::create("tr");
            tr.write = 1'b1;
            tr.addr = vif.monitor_cb.awaddr;
            tr.wdata = vif.monitor_cb.wdata;
            tr.wstrb = vif.monitor_cb.wstrb;

            @(vif.monitor_cb iff (vif.monitor_cb.bvalid && vif.monitor_cb.bready));
            ap.write(tr);
            `uvm_info("MON", $sformatf("WRITE %s", tr.convert2string()), UVM_MEDIUM)
        end
    endtask

    task monitor_read();
        gpio_transaction tr;
        forever begin
            @(vif.monitor_cb iff vif.monitor_cb.arvalid);
            tr = gpio_transaction::type_id::create("tr");
            tr.write = 1'b0;
            tr.addr = vif.monitor_cb.araddr;

            @(vif.monitor_cb iff (vif.monitor_cb.rvalid && vif.monitor_cb.rready));
            tr.rdata = vif.monitor_cb.rdata;
            ap.write(tr);
            `uvm_info("MON", $sformatf("READ  %s", tr.convert2string()), UVM_MEDIUM)
        end
    endtask
endclass
