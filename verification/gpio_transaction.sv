`timescale 1ns / 1ps

// CR  = 0x00
// IDR = 0x04
// ODR = 0x08

typedef enum logic [3:0] {
    GPIO_CR  = 4'h0,
    GPIO_IDR = 4'h4,
    GPIO_ODR = 4'h8
} gpio_reg_e;

class gpio_transaction extends uvm_sequence_item;
    `uvm_object_utils(gpio_transaction)

    rand logic        write;       // 1=write, 0=read
    rand logic [3:0]  addr;
    rand logic [31:0] wdata;
         logic [31:0] rdata;
    rand logic [3:0]  wstrb;

    constraint addr_c {
        addr inside {GPIO_CR, GPIO_IDR, GPIO_ODR};
    }

    // constraint wstrb_c {
    //     wstrb == 4'hF;
    // }

    constraint write_addr_c {
        write == 1'b1 -> addr inside {GPIO_CR, GPIO_ODR};
    }

    function new(string name = "gpio_transaction");
        super.new(name);
    endfunction

    function string convert2string();
        if (write)
            return $sformatf("WRITE addr=0x%01h data=0x%08h strb=0x%1h",
                addr, wdata, wstrb);
        else
            return $sformatf("READ  addr=0x%01h rdata=0x%08h",
                addr, rdata);
    endfunction
endclass
