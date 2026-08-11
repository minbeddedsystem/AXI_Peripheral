`timescale 1ns / 1ps

class gpio_coverage extends uvm_subscriber #(gpio_transaction);
    `uvm_component_utils(gpio_coverage)

    gpio_transaction tr;

    covergroup gpio_cg;
        option.per_instance = 1;

        cp_addr: coverpoint tr.addr {
            bins cr = {4'h0}; bins idr = {4'h4}; bins odr = {4'h8};
        }

        cp_rw: coverpoint tr.write {
            bins write_op = {1'b1}; bins read_op = {1'b0};
        }

        cp_wdata: coverpoint tr.wdata[7:0] {
            bins data_zero = {8'h00};
            bins data_max = {8'hFF};
            bins data_alt_a = {8'hAA};
            bins data_alt_5 = {8'h55};
            bins data_low = {[8'h01 : 8'h3F]};
            bins data_mid = {[8'h40 : 8'hBF]};
            bins data_high = {[8'hC0 : 8'hFE]};
        }

        cp_wstrb: coverpoint tr.wstrb {
            bins full = {4'hF};
            bins byte0 = {4'h1};
            bins byte1 = {4'h2};
            bins byte2 = {4'h4};
            bins byte3 = {4'h8};
        }

        cx_addr_rw: cross cp_addr, cp_rw{
            ignore_bins idr_write = binsof (cp_addr.idr) && binsof (cp_rw.write_op);
        }

        cx_data_rw: cross cp_wdata, cp_rw{
            ignore_bins read_data = binsof (cp_rw.read_op);
        }

    endgroup

    function new(string name, uvm_component parent);
        super.new(name, parent);
        gpio_cg = new();
    endfunction

    function void write(gpio_transaction t);
        tr = t;
        gpio_cg.sample();
    endfunction

    function void report_phase(uvm_phase phase);
        super.report_phase(phase);
        `uvm_info("COV", "================================================", UVM_LOW)
        `uvm_info("COV", "=========== Function Coverage 결과 =============", UVM_LOW)
        `uvm_info("COV", $sformatf("전체              : %6.2f %%", gpio_cg.get_inst_coverage()),
                  UVM_LOW)
        `uvm_info("COV", $sformatf(
                  "주소 (CR/IDR/ODR) : %6.2f %%", gpio_cg.cp_addr.get_inst_coverage()), UVM_LOW)
        `uvm_info("COV", $sformatf(
                  "방향 (R/W)        : %6.2f %%", gpio_cg.cp_rw.get_inst_coverage()), UVM_LOW)
        `uvm_info("COV", $sformatf(
                  "write 데이터      : %6.2f %%", gpio_cg.cp_wdata.get_inst_coverage()), UVM_LOW)
        `uvm_info("COV", $sformatf(
                  "WSTRB             : %6.2f %%", gpio_cg.cp_wstrb.get_inst_coverage()), UVM_LOW)
        `uvm_info("COV", $sformatf(
                  "주소 × 방향       : %6.2f %%", gpio_cg.cx_addr_rw.get_inst_coverage()),
                  UVM_LOW)
        `uvm_info("COV", $sformatf(
                  "데이터 × 방향     : %6.2f %%", gpio_cg.cx_data_rw.get_inst_coverage()),
                  UVM_LOW)
        `uvm_info("COV", "================================================", UVM_LOW)

        if (gpio_cg.get_inst_coverage() < 100.0)
            `uvm_warning("COV",
                         "커버리지 100% 미달! 시나리오를 추가하거나 테스트를 더 진행하세요.")
    endfunction
endclass
