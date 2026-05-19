module padding #(
    parameter WIDTH = 430,
    parameter HEIGHT = 554,
    parameter INPUT_FILE = "output_gray.txt",
    parameter OUTPUT_FILE = "padded_img.txt",
    parameter IMGSIZE = WIDTH*HEIGHT
)

(
    input wire clk,
    output reg pad_done
);

integer row_pad;
integer col_pad;
reg[7:0] img_data [0:IMGSIZE-1];
reg[7:0] padded_img [0:(WIDTH+2)*(HEIGHT+2)-1];

initial begin
    $readmemh(INPUT_FILE, img_data);
    row_pad = 0;
    col_pad = 0;
    pad_done = 0;
end


always @(posedge clk) begin
    if(row_pad < HEIGHT+2 ) begin
        if(row_pad == 0 || row_pad == HEIGHT+1) begin
            padded_img[row_pad*(WIDTH+2) + col_pad] <= 0;
        end else if (col_pad==0 || col_pad == WIDTH+1)begin
            padded_img[row_pad*(WIDTH+2) + col_pad] <= 0;
        end
        else begin
            padded_img[row_pad*(WIDTH+2) + col_pad] <= img_data[(row_pad-1)*WIDTH + (col_pad-1)];
        end
        if(col_pad < WIDTH+1) begin
            col_pad <= col_pad + 1;
        end else begin
            col_pad <= 0;
            row_pad <= row_pad + 1;
        end
    end else if (pad_done ==0) begin
        $display("Padding done, starting median filter...");
        $writememh(OUTPUT_FILE, padded_img);
        pad_done <= 1;
    end
end


endmodule