`timescale 1ns/1ps

module sync_fifo #(
    parameter int WIDTH = 8,    // bits per entry
    parameter int DEPTH = 16    // number of entries (must be a power of 2)
) (
    input logic                     clk,
    input logic                     rst_n,
    input logic                     push,
    input logic [WIDTH-1:0]         wdata,
    input logic                     pop,
    output logic [WIDTH-1:0]        rdata,
    output logic                    full,
    output logic                    empty,
    output logic [$clog2(DEPTH):0]  count
);

    // 1. Internal Sizes and Signals
    localparam int AW = $clog2(DEPTH); // 16 entries --> 4 bits
    localparam logic [AW:0] FULL_COUNT = DEPTH; // DEPTH sized to count's width to avoid width-mismatch lint warning

    logic [WIDTH-1:0] mem [0:DEPTH-1];
    logic [AW-1:0]    wr_ptr, rd_ptr;
    logic             do_push, do_pop;

    // 2. Requests Accepted
    assign do_push = push && !full;
    assign do_pop  = pop  && !empty;


    // 3. Storage
    always_ff @(posedge clk) begin
        if (do_push) mem[wr_ptr] <= wdata;
    end

    // 4. Pointers and Count
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            wr_ptr <= '0;
            rd_ptr <= '0;
            count  <= '0;
        end else begin
            if (do_push) wr_ptr <= wr_ptr + 1'b1;  // If push is accepted, move wr_ptr 1 place forward
            if (do_pop)  rd_ptr <= rd_ptr + 1'b1;  // If pop is accepted, move rd_ptr 1 place forward

            case ({do_push, do_pop})
                2'b10:   count <= count + 1'b1;
                2'b01:   count <= count - 1'b1;
                default: count <= count;
            endcase
        end
    end

    // 5. Outputs
    assign rdata = mem[rd_ptr];
    assign empty = (count == 0);
    assign full  = (count == FULL_COUNT);
endmodule