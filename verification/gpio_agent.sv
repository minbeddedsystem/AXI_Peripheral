`timescale 1ns / 1ps

class gpio_agent extends uvm_agent;
    `uvm_component_utils(gpio_agent)

    gpio_driver driver;
    gpio_monitor monitor;
    uvm_sequencer #(gpio_transaction) sequencer;
    uvm_analysis_port #(gpio_transaction) ap;

    function new(string name = "gpio_agent", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        sequencer = uvm_sequencer#(gpio_transaction)::type_id::create("sequencer", this);
        driver    = gpio_driver::type_id::create("driver", this);
        monitor   = gpio_monitor::type_id::create("monitor", this);
        ap        = new("ap", this);
    endfunction

    function void connect_phase(uvm_phase phase);
        driver.seq_item_port.connect(sequencer.seq_item_export);
        monitor.ap.connect(ap);
    endfunction

endclass
