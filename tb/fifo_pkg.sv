package fifo_pkg;
    import fifo_cfg_pkg::*;                             // Gives WIDTH and DEPTH
    typedef virtual fifo_if #(.WIDTH(WIDTH), .DEPTH(DEPTH)) vif_t;

    // Classes
    class fifo_txn;
        
        // Stimulus: Chosen by us, so they are rand
        rand bit             push;              // 1 = try to write this clock cycle
        rand bit             pop;               // 1 = try to read this clock cycle
        rand bit [WIDTH-1:0] wdata;             // data to write if push is 1

        // Observed: FIFO decides these
        bit [WIDTH-1:0]      rdata;             // what the FIFO showed on rdata
        bit                  full;              // the FIFO's full flag
        bit                  empty;             // the FIFO's empty flag
        int unsigned         count;             // the FIFO's count

        // Print every field for debugging
        function string convert2string();
            return $sformatf("push=%0b pop=%0b wdata=%02h | rdata=%02h full=%0b empty=%0b count=%0d",
                            push, pop, wdata, rdata, full, empty, count);
        endfunction 
    endclass

    class fifo_driver;
        vif_t               vif;        // pointer to the real pins
        mailbox #(fifo_txn) gen2drv;    // where transactions arrive from the generator

        function new(vif_t vif, mailbox #(fifo_txn) gen2drv);
            this.vif        = vif;
            this.gen2drv    = gen2drv;
        endfunction

        // Hold the FIFO in reset for a few cycles, with all inputs at 0
        task reset();
            vif.rst_n <= 1'b0;
            vif.push  <= 1'b0;
            vif.pop   <= 1'b0;
            vif.wdata <= '0;
            repeat (3) @(posedge vif.clk);      // wait three clock cycles
            vif.rst_n <= 1'b1;                  // release reset
        endtask

        // Forever: wait for a clock edge, then drive the next transaction
        task run();
            fifo_txn t;
            forever begin
                gen2drv.get(t);             // wait for a transaction
                @(posedge vif.clk);         // wait for the edge
                vif.push    <= t.push;
                vif.pop     <= t.pop;
                vif.wdata   <= t.wdata;
            end
        endtask 
    endclass

    class fifo_monitor;
        vif_t               vif;
        mailbox #(fifo_txn) mon2scb;    // where observations go to the scoreboard

        function new(vif_t vif, mailbox #(fifo_txn) mon2scb);
            this.vif        = vif;
            this.mon2scb    = mon2scb;
        endfunction

        task run();
            fifo_txn t;
            forever begin
                @(posedge vif.clk);
                if (vif.rst_n) begin            // skip cycles during reset
                    t = new();                  // NEW object every cycle
                    t.push   = vif.push;
                    t.pop    = vif.pop;
                    t.wdata  = vif.wdata;
                    t.full   = vif.full;
                    t.empty  = vif.empty;
                    t.count  = vif.count;
                    t.rdata  = vif.rdata;

                    mon2scb.put(t);             // send it to the scoreboard
                end
            end
        endtask
    endclass
endpackage