interface fifo_if #(parameter int WIDTH = 8, parameter int DEPTH = 16)
                   (input logic clk);

    logic                   rst_n;      // to FIFO: active-low reset
    logic                   push;       // to FIFO: write request
    logic [WIDTH-1:0]       wdata;      // to FIFO: write data
    logic                   pop;        // to FIFO: read request
    logic [WIDTH-1:0]       rdata;      // from FIFO: oldest entry
    logic                   full;       // from FIFO: full status
    logic                   empty;      // from FIFO: empty status
    logic [$clog2(DEPTH):0] count;      // from FIFO: entry count
    
endinterface 