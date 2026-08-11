`timescale 1ns / 1ps

class gpio_scoreboard extends uvm_scoreboard;
    `uvm_component_utils(gpio_scoreboard)

    uvm_analysis_imp #(gpio_transaction, gpio_scoreboard) ap;

    logic [31:0] ref_cr;   // slv_reg0 = CR  (0x00)
    logic [31:0] ref_idr;  // slv_reg1 = IDR (0x04)
    logic [31:0] ref_odr;  // slv_reg2 = ODR (0x08)

    int pass_cnt, fail_cnt;

    function new(string name = "gpio_scoreboard", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        ap = new("ap", this);
        ref_cr  = 32'h0;
        ref_idr = 32'h0;
        ref_odr = 32'h0;
        pass_cnt = 0;
        fail_cnt = 0;
    endfunction

    function void write(gpio_transaction tr);
        if (tr.write) begin
            case (tr.addr)
                4'h0: begin
                    ref_cr = apply_wstrb(ref_cr, tr.wdata, tr.wstrb);
                    `uvm_info("SB", $sformatf("CR  write: 0x%08h", ref_cr), UVM_MEDIUM)
                end
                4'h8: begin
                    ref_odr = apply_wstrb(ref_odr, tr.wdata, tr.wstrb);
                    `uvm_info("SB", $sformatf("ODR write: 0x%08h", ref_odr), UVM_MEDIUM)
                end
                default: `uvm_warning("SB", $sformatf("Unknown write addr: 0x%01h", tr.addr))
            endcase
        end else begin
            logic [31:0] exp;
            case (tr.addr)
                4'h0: exp = ref_cr;
                4'h4: exp = ref_idr;
                4'h8: exp = ref_odr;
                default: exp = 32'h0;
            endcase

            if (tr.addr == 4'h4) begin
                pass_cnt++;
                `uvm_info("SB", $sformatf("PASS IDR read: 0x%08h (external input)", tr.rdata), UVM_MEDIUM)
            end else if (tr.rdata === exp) begin
                pass_cnt++;
                `uvm_info("SB", $sformatf("PASS addr=0x%01h exp=0x%08h got=0x%08h",
                    tr.addr, exp, tr.rdata), UVM_MEDIUM)
            end else begin
                fail_cnt++;
                `uvm_error("SB", $sformatf("FAIL addr=0x%01h exp=0x%08h got=0x%08h",
                    tr.addr, exp, tr.rdata))
            end
        end
    endfunction

    function logic [31:0] apply_wstrb(logic [31:0] orig, logic [31:0] wdata, logic [3:0] wstrb);
        logic [31:0] result = orig;
        for (int i = 0; i < 4; i++) begin
            if (wstrb[i]) result[(i*8)+:8] = wdata[(i*8)+:8];
        end
        return result;
    endfunction

    function void report_phase(uvm_phase phase);
        `uvm_info("SB", $sformatf("=== Result: PASS=%0d  FAIL=%0d ===",
            pass_cnt, fail_cnt), UVM_NONE)
        if (fail_cnt > 0)
            `uvm_error("SB", "TEST FAILED")
        else
            `uvm_info("SB", "TEST PASSED", UVM_NONE)
    endfunction
endclass
