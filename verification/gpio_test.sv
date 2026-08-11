`timescale 1ns / 1ps

class gpio_write_test extends uvm_test;
    `uvm_component_utils(gpio_write_test)

    gpio_env env;

    function new(string name = "gpio_write_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        env = gpio_env::type_id::create("env", this);
    endfunction

    task run_phase(uvm_phase phase);
        gpio_write_seq seq;
        phase.raise_objection(this);
        seq = gpio_write_seq::type_id::create("seq");
        seq.start(env.agent.sequencer);
        #200;
        phase.drop_objection(this);
    endtask
endclass

class gpio_rw_test extends uvm_test;
    `uvm_component_utils(gpio_rw_test)

    gpio_env env;

    function new(string name = "gpio_rw_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        env = gpio_env::type_id::create("env", this);
    endfunction

    task run_phase(uvm_phase phase);
        gpio_rw_seq seq;
        phase.raise_objection(this);
        seq = gpio_rw_seq::type_id::create("seq");
        seq.start(env.agent.sequencer);
        #200;
        phase.drop_objection(this);
    endtask
endclass

class gpio_stopwatch_test extends uvm_test;
    `uvm_component_utils(gpio_stopwatch_test)

    gpio_env env;

    function new(string name = "gpio_stopwatch_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        env = gpio_env::type_id::create("env", this);
    endfunction

    task run_phase(uvm_phase phase);
        gpio_stopwatch_seq seq;
        phase.raise_objection(this);
        seq = gpio_stopwatch_seq::type_id::create("seq");
        seq.start(env.agent.sequencer);
        #200;
        phase.drop_objection(this);
    endtask
endclass

class gpio_wstrb_test extends uvm_test;
    `uvm_component_utils(gpio_wstrb_test)

    gpio_env env;

    function new(string name = "gpio_wstrb_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        env = gpio_env::type_id::create("env", this);
    endfunction

    task run_phase(uvm_phase phase);
        gpio_wstrb_seq seq;
        phase.raise_objection(this);
        seq = gpio_wstrb_seq::type_id::create("seq");
        seq.start(env.agent.sequencer);
        #200;
        phase.drop_objection(this);
    endtask
endclass

class gpio_corner_test extends uvm_test;
    `uvm_component_utils(gpio_corner_test)

    gpio_env env;

    function new(string name = "gpio_corner_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        env = gpio_env::type_id::create("env", this);
    endfunction

    task run_phase(uvm_phase phase);
        gpio_corner_seq seq;
        phase.raise_objection(this);
        seq = gpio_corner_seq::type_id::create("seq");
        seq.start(env.agent.sequencer);
        #200;
        phase.drop_objection(this);
    endtask
endclass