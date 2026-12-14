`timescale 1ns/1ps
`include "fifo_cfg_pkg.sv"
`include "fifo_if.sv"
`include "fifo_pkg.sv"


module tb_top; 
    import fifo_pkg::*;         // classes
    import fifo_cfg_pkg::*;     // WIDTH and DEPTH

    logic clk = 1'b0;
    always #5 clk = ~clk;

    fifo_if #(.WIDTH(WIDTH), .DEPTH(DEPTH)) vif (clk);

    sync_fifo #(.WIDTH(WIDTH), .DEPTH(DEPTH)) dut (
        .clk    (clk),
        .rst_n  (vif.rst_n),
        .push   (vif.push),
        .pop    (vif.pop),
        .wdata  (vif.wdata),
        .rdata  (vif.rdata),
        .full   (vif.full),
        .empty  (vif.empty),
        .count  (vif.count)
    );
    mailbox #(fifo_txn) gen2drv = new();        // stimulus: test --> driver
    mailbox #(fifo_txn) mon2scb = new();        // observations: monitor --> printer

    fifo_driver  drv;
    fifo_monitor mon;

    task automatic send(bit push, bit pop, bit [WIDTH-1:0] data);
        fifo_txn t;
        t = new();              // a NEW object for each transaction
        t.push  = push;
        t.pop   = pop;
        t.wdata = data;
        gen2drv.put(t);         // hand to the driver
    endtask

    task automatic print_monitor();
        fifo_txn t;
        forever begin
            mon2scb.get(t);     // wait for the monitor's next observation
            $display("%4d ns %s", $time, t.convert2string());
        end
    endtask

    initial begin
        drv = new(vif, gen2drv);
        mon = new(vif, mon2scb);

        drv.reset();            // Reset the FIFO

        fork
            drv.run();
            mon.run();
            print_monitor();
        join_none

        // Stimulus: one send() per clock cycle
        send(1, 0, 8'hAA);  // push AA          --> holds AA
        send(1, 0, 8'hBB);  // push BB          --> holds AA, BB
        send(1, 0, 8'hCC);  // push CC          --> holds AA, BB, CC
        send(0, 1, 8'h00);  // pop: expect AA   --> holds BB, CC
        send(1, 1, 8'hDD);  // push DD + pop: expect BB, count stays 2
        send(0, 1, 8'h00);  // pop: expect CC
        send(0, 1, 8'h00);  // pop: expect DD   --> now empty
        send(0, 1, 8'h00);  // pop on empty: ignored, count stays 0
        send(0, 0, 8'h00);  // idle: release push/pop

        // Let the transactions finish, then stop
        repeat (12) @(posedge clk);
        $finish;
    end 
endmodule