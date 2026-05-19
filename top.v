module top #(
    parameter WIDTH = 430,
    parameter HEIGHT = 554,
    parameter INPUT_FILE = "output_gray.txt",
    parameter OUTPUT_FILE = "img_out.txt",
    parameter IMGSIZE = WIDTH*HEIGHT,
    parameter ALPHA = 0.1
)

(
    input wire clk,
    output reg row_done,
    output reg col_done
);

reg[7:0] img_data [0:IMGSIZE-1];
reg[7:0] output_img [0:IMGSIZE-1];
reg[7:0] padded_img [0:(WIDTH+2)*(HEIGHT+2)-1];
reg pad_done;
reg[11:0] row;
reg[11:0] col;
reg[11:0] write_row;
reg[11:0] write_col;
reg[11:0] row_pad;
reg[11:0] col_pad;
reg write_valid;
reg[7:0] pixel_data_0, pixel_data_1, pixel_data_2, pixel_data_3, pixel_data_4, pixel_data_5, pixel_data_6, pixel_data_7, pixel_data_8;
wire [7:0] median_value;
wire [3:0] count_smaller;
wire [3:0] count_larger;
assign count_smaller = (pixel_data_0 <= pixel_data_4* (1 - ALPHA)) + 
                       (pixel_data_1 <= pixel_data_4* (1 - ALPHA)) + 
                       (pixel_data_2 <= pixel_data_4* (1 - ALPHA)) + 
                       (pixel_data_3 <= pixel_data_4* (1 - ALPHA)) + 
                       (pixel_data_5 <= pixel_data_4* (1 - ALPHA)) + 
                       (pixel_data_6 <= pixel_data_4* (1 - ALPHA)) + 
                       (pixel_data_7 <= pixel_data_4* (1 - ALPHA)) + 
                       (pixel_data_8 <= pixel_data_4* (1 - ALPHA));
assign count_larger = (pixel_data_0 >= pixel_data_4* (1 + ALPHA)) + 
                      (pixel_data_1 >= pixel_data_4* (1 + ALPHA)) + 
                      (pixel_data_2 >= pixel_data_4* (1 + ALPHA)) + 
                      (pixel_data_3 >= pixel_data_4* (1 + ALPHA)) + 
                      (pixel_data_5 >= pixel_data_4* (1 + ALPHA)) + 
                      (pixel_data_6 >= pixel_data_4* (1 + ALPHA)) + 
                      (pixel_data_7 >= pixel_data_4* (1 + ALPHA)) + 
                      (pixel_data_8 >= pixel_data_4* (1 + ALPHA));
median median_inst(
    .pixel_data_0(pixel_data_0),
    .pixel_data_1(pixel_data_1),
    .pixel_data_2(pixel_data_2),
    .pixel_data_3(pixel_data_3),
    .pixel_data_4(pixel_data_4),
    .pixel_data_5(pixel_data_5),
    .pixel_data_6(pixel_data_6),
    .pixel_data_7(pixel_data_7),
    .pixel_data_8(pixel_data_8),
    .median_value(median_value)
);
initial begin
    row = 1;
    col = 1;
    write_row = 0;
    write_col = 0;
    write_valid = 0;
    row_done = 0;
    col_done = 0;
    row_pad = 0;
    col_pad = 0;
    pad_done = 0;
    $readmemh(INPUT_FILE, img_data);
    $display("Loaded input image to top module.");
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
        pad_done <= 1;
    end
end

always @(posedge clk) begin
    if(pad_done) begin
        if (write_valid) begin
            if ((count_larger > 6) ||
                (count_smaller > 6)) begin
                output_img[(write_row-1)*WIDTH + (write_col-1)] <= median_value;
            end else begin
                output_img[(write_row-1)*WIDTH + (write_col-1)] <= pixel_data_4;
            end
        end

        if (row < HEIGHT+1) begin
            if (col < WIDTH+1) begin
                // Capture pixel window for next-cycle median write
                pixel_data_0 <= padded_img[(row-1)*(WIDTH+2) + (col-1)];
                pixel_data_1 <= padded_img[(row-1)*(WIDTH+2) + col];
                pixel_data_2 <= padded_img[(row-1)*(WIDTH+2) + (col+1)];
                pixel_data_3 <= padded_img[row*(WIDTH+2) + (col-1)];
                pixel_data_4 <= padded_img[row*(WIDTH+2) + col];
                pixel_data_5 <= padded_img[row*(WIDTH+2) + (col+1)];
                pixel_data_6 <= padded_img[(row+1)*(WIDTH+2) + (col-1)];
                pixel_data_7 <= padded_img[(row+1)*(WIDTH+2) + col];
                pixel_data_8 <= padded_img[(row+1)*(WIDTH+2) + (col+1)];
                write_row <= row;
                write_col <= col;
                write_valid <= 1;
                col <= col + 1;
            end else begin
                col <= 1;
                row <= row + 1;
                write_valid <= 0;
            end
        end else begin
            // Write output image to file
            $display("Processing complete. Output image saved to %s", OUTPUT_FILE);
            $writememh(OUTPUT_FILE, output_img);
            row_done <= 1;
            col_done <= 1;
            write_valid <= 0;
        end
    end

end

endmodule