module compare_and_swap(
    input wire [7:0] a,
    input wire [7:0] b,
    output reg [7:0] min,
    output reg [7:0] max
);
always @(*) begin
    if (a < b) begin
        min = a;
        max = b;
    end else begin
        min = b;
        max = a;
    end
end
endmodule

module Sort3(
    input wire [7:0] a,
    input wire [7:0] b,
    input wire [7:0] c,
    output reg [7:0] min,
    output reg [7:0] mid,
    output reg [7:0] max
);
wire [7:0] min_ab, max_ab;
compare_and_swap cas1(
    .a(a),
    .b(b),
    .min(min_ab),
    .max(max_ab)
);
wire [7:0] min_abc, max_abc;
compare_and_swap cas2(
    .a(min_ab),
    .b(c),
    .min(min_abc),
    .max(max_abc)
);
wire [7:0] mid_val,max_val;
compare_and_swap cas3(
    .a(max_ab),
    .b(c),
    .min(mid_val),
    .max(max_val)
);

always @(*) begin
    min = min_abc;
    mid = mid_val;
    max = max_val;  
end

endmodule

module median(
    input wire [7:0] pixel_data_0, pixel_data_1, pixel_data_2, pixel_data_3, pixel_data_4, pixel_data_5, pixel_data_6, pixel_data_7, pixel_data_8,
    output reg [7:0] median_value
);

wire [7:0] min_0, mid_0, max_0;
Sort3 sort0(
    .a(pixel_data_0),
    .b(pixel_data_1),
    .c(pixel_data_2),
    .min(min_0),
    .mid(mid_0),
    .max(max_0)
);
wire [7:0] min_1, mid_1, max_1;
Sort3 sort1(
    .a(pixel_data_3),
    .b(pixel_data_4),
    .c(pixel_data_5),
    .min(min_1),
    .mid(mid_1),
    .max(max_1)
);
wire [7:0] min_2, mid_2, max_2;
Sort3 sort2(
    .a(pixel_data_6),
    .b(pixel_data_7),
    .c(pixel_data_8),
    .min(min_2),
    .mid(mid_2),
    .max(max_2)
);
wire [7:0] min_temp,min_max;
compare_and_swap cas_min(
    .a(min_0),
    .b(min_1),
    .min(),
    .max(min_temp)
);
compare_and_swap cas_mid(
    .a(min_temp),
    .b(min_2),
    .min(),
    .max(min_max)
);

wire [7:0] mid_min,mid_mid,mid_max;
Sort3 sort_mid(
    .a(mid_0),
    .b(mid_1),
    .c(mid_2),
    .min(mid_min),
    .mid(mid_mid),
    .max(mid_max)
);
wire [7:0] max_temp,max_min;
compare_and_swap cas_max(
    .a(max_0),
    .b(max_1),
    .min(max_temp),
    .max()
);
compare_and_swap cas_max2(
    .a(max_temp),
    .b(max_2),
    .min(max_min),
    .max()
);
wire[7:0] final_mid;
Sort3 sort_final(
    .a(min_max),
    .b(mid_mid),
    .c(max_min),
    .min(),
    .mid(final_mid),
    .max()
);
always @(*) begin
    median_value = final_mid;
end

endmodule
