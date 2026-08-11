`timescale 1ns / 1ps

class gpio_env extends uvm_env;
    `uvm_component_utils(gpio_env)

    gpio_agent      agent;
    gpio_scoreboard scoreboard;
    gpio_coverage   coverage;

    function new(string name = "gpio_env", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        agent      = gpio_agent::type_id::create("agent", this);
        scoreboard = gpio_scoreboard::type_id::create("scoreboard", this);
        coverage   = gpio_coverage::type_id::create("coverage", this);
    endfunction

    function void connect_phase(uvm_phase phase);
        agent.ap.connect(scoreboard.ap);
        agent.ap.connect(coverage.analysis_export);
    endfunction
endclass