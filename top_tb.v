module testbench;

parameter WIDTH = 430;
parameter HEIGHT = 554;
parameter INPUT_FILE = "output_gray.txt";
parameter OUTPUT_FILE = "img_out.txt";
parameter IMGSIZE = WIDTH*HEIGHT;

reg clk;
wire row_done;
wire col_done;
initial begin
    clk = 0;
end
always #5 clk = ~clk;



top #(
    .WIDTH(WIDTH),
    .HEIGHT(HEIGHT),
    .INPUT_FILE(INPUT_FILE),
    .OUTPUT_FILE(OUTPUT_FILE),
    .IMGSIZE(IMGSIZE)
) top_inst (
    .clk(clk),
    .row_done(row_done),
    .col_done(col_done)
);

always @(posedge clk) begin
    if (row_done && col_done) begin
        $finish;
    end
end

endmodule