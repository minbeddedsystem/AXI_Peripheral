`timescale 1ns / 1ps

class gpio_write_seq extends uvm_sequence #(gpio_transaction);
    `uvm_object_utils(gpio_write_seq)

    function new(string name = "gpio_write_seq");
        super.new(name);
    endfunction

    task body();
        gpio_transaction tr;

        tr = gpio_transaction::type_id::create("tr");
        start_item(tr);
        if (!tr.randomize() with {
                write == 1'b1;
                addr == GPIO_CR;
                wdata == 32'hFF;
            })
            `uvm_fatal("SEQ", "Randomize failed")
        finish_item(tr);

        repeat (4) begin
            tr = gpio_transaction::type_id::create("tr");
            start_item(tr);
            if (!tr.randomize() with {
                    write == 1'b1;
                    addr == GPIO_ODR;
                    wstrb == 4'hF;
                })
                `uvm_fatal("SEQ", "Randomize failed")
            finish_item(tr);
        end
    endtask
endclass

class gpio_rw_seq extends uvm_sequence #(gpio_transaction);
    `uvm_object_utils(gpio_rw_seq)

    function new(string name = "gpio_rw_seq");
        super.new(name);
    endfunction

    task body();
        gpio_transaction wr, rd;

        wr = gpio_transaction::type_id::create("wr_cr");
        start_item(wr);
        if (!wr.randomize() with {
                write == 1'b1;
                addr == GPIO_CR;
                wdata == 32'hFF;
            })
            `uvm_fatal("SEQ", "Randomize failed")
        finish_item(wr);

        repeat (4) begin
            wr = gpio_transaction::type_id::create("wr");
            start_item(wr);
            if (!wr.randomize() with {
                    write == 1'b1;
                    addr == GPIO_ODR;
                    wstrb == 4'hF;
                })
                `uvm_fatal("SEQ", "Randomize failed")
            finish_item(wr);

            rd = gpio_transaction::type_id::create("rd");
            start_item(rd);
            if (!rd.randomize() with {
                    write == 1'b0;
                    addr == GPIO_ODR;
                })
                `uvm_fatal("SEQ", "Randomize failed")
            finish_item(rd);
        end
    endtask
endclass

class gpio_stopwatch_seq extends uvm_sequence #(gpio_transaction);
    `uvm_object_utils(gpio_stopwatch_seq)

    function new(string name = "gpio_stopwatch_seq");
        super.new(name);
    endfunction

    task body();
        gpio_transaction tr;

        tr = gpio_transaction::type_id::create("fnd_cr");
        start_item(tr);
        if (!tr.randomize() with {
                write == 1'b1;
                addr == GPIO_CR;
                wdata == 32'hFF;
            })
            `uvm_fatal("SEQ", "Randomize failed")
        finish_item(tr);

        tr = gpio_transaction::type_id::create("led_cr");
        start_item(tr);
        if (!tr.randomize() with {
                write == 1'b1;
                addr == GPIO_CR;
                wdata == 32'hFF;
            })
            `uvm_fatal("SEQ", "Randomize failed")
        finish_item(tr);

        repeat (8) begin
            tr = gpio_transaction::type_id::create("fnd_odr");
            start_item(tr);
            if (!tr.randomize() with {
                    write == 1'b1;
                    addr == GPIO_ODR;
                    wstrb == 4'hF;
                })
                `uvm_fatal("SEQ", "Randomize failed")
            finish_item(tr);
        end

        tr = gpio_transaction::type_id::create("get_odr");
        start_item(tr);
        if (!tr.randomize() with {
                write == 1'b0;
                addr == GPIO_ODR;
            })
            `uvm_fatal("SEQ", "Randomize failed")
        finish_item(tr);

        tr = gpio_transaction::type_id::create("btn_idr");
        start_item(tr);
        if (!tr.randomize() with {
                write == 1'b0;
                addr == GPIO_IDR;
            })
            `uvm_fatal("SEQ", "Randomize failed")
        finish_item(tr);

        tr = gpio_transaction::type_id::create("cr_rd");
        start_item(tr);
        if (!tr.randomize() with {
                write == 1'b0;
                addr == GPIO_CR;
            })
            `uvm_fatal("SEQ", "Randomize failed")
        finish_item(tr);
    endtask
endclass

class gpio_wstrb_seq extends uvm_sequence #(gpio_transaction);
    `uvm_object_utils(gpio_wstrb_seq)

    function new(string name = "gpio_wstrb_seq");
        super.new(name);
    endfunction

    task body();
        gpio_transaction tr;
        logic [3:0] strbs[5] = '{4'hF, 4'h1, 4'h2, 4'h4, 4'h8};

        foreach (strbs[i]) begin
            tr = gpio_transaction::type_id::create("tr");
            start_item(tr);
            if (!tr.randomize() with {
                    write == 1'b1;
                    addr == GPIO_ODR;
                    wstrb == strbs[i];
                })
                `uvm_fatal("SEQ", "Randomize failed")
            finish_item(tr);
        end
    endtask
endclass

class gpio_corner_seq extends uvm_sequence #(gpio_transaction);
    `uvm_object_utils(gpio_corner_seq)

    function new(string name = "gpio_corner_seq");
        super.new(name);
    endfunction

    task body();
        gpio_transaction tr;
        logic [31:0] corners[4] = '{32'h00000000, 32'hFFFFFFFF, 32'hAAAAAAAA, 32'h55555555};
        foreach (corners[i]) begin
            tr = gpio_transaction::type_id::create("tr");
            start_item(tr);
            if (!tr.randomize() with {
                    write == 1'b1;
                    addr == GPIO_ODR;
                    wdata == corners[i];
                    wstrb == 4'hF;
                })
                `uvm_fatal("SEQ", "Randomize failed")
            finish_item(tr);
        end
    endtask
endclass
