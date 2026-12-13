package fifo_pkg;
    import fifo_cfg_pkg::*;                             // Gives WIDTH and DEPTH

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
endpackage