/*-----------------------------------------------------------------------
Module: osd_text_overlay
显示文字
-----------------------------------------------------------------------*/

`timescale 1ns/1ps

module osd_text_overlay
#(
    parameter IMG_WIDTH = 1280,
    parameter IMG_HEIGHT = 720,
    parameter TEXT_START_X = 10,  // 起始X坐标
    parameter TEXT_START_Y = 10   // 起始Y坐标
)
(
    input               clk,
    input               rst_n,
    
  
    input       [7:0]   display_mode,     
    input       [10:0]  pixel_x,          
    input       [10:0]  pixel_y,         
    
    
    input               grid_enable,      
    input               grid_size,        
    input               cross_enable,     
    input       [1:0]   overlay_color,    
    input               osd_text_enable,  
    
    // 输入视频流
    input               in_vsync,
    input               in_href,
    input       [7:0]   in_r,
    input       [7:0]   in_g,
    input       [7:0]   in_b,
    
    // 输出视频流（叠加文字后）
    output reg          out_vsync,
    output reg          out_href,
    output reg  [7:0]   out_r,
    output reg  [7:0]   out_g,
    output reg  [7:0]   out_b
);

// 字符尺寸
localparam CHAR_WIDTH = 8;
localparam CHAR_HEIGHT = 16;


wire in_text_region_orig = (pixel_x >= TEXT_START_X && pixel_x < TEXT_START_X + 8 * CHAR_WIDTH &&
                            pixel_y >= TEXT_START_Y && pixel_y < TEXT_START_Y + CHAR_HEIGHT);


wire in_text_region_mwb = (pixel_x >= TEXT_START_X && pixel_x < TEXT_START_X + 3 * CHAR_WIDTH &&
                           pixel_y >= TEXT_START_Y && pixel_y < TEXT_START_Y + CHAR_HEIGHT);


wire in_text_region_awb = (pixel_x >= TEXT_START_X && pixel_x < TEXT_START_X + 3 * CHAR_WIDTH &&
                           pixel_y >= TEXT_START_Y && pixel_y < TEXT_START_Y + CHAR_HEIGHT);


wire in_text_region_dim = (pixel_x >= TEXT_START_X && pixel_x < TEXT_START_X + 3 * CHAR_WIDTH &&
                           pixel_y >= TEXT_START_Y && pixel_y < TEXT_START_Y + CHAR_HEIGHT);


wire in_text_region_denoise = (pixel_x >= TEXT_START_X && pixel_x < TEXT_START_X + 7 * CHAR_WIDTH &&
                               pixel_y >= TEXT_START_Y && pixel_y < TEXT_START_Y + CHAR_HEIGHT);


wire in_text_region_comb = (pixel_x >= TEXT_START_X && pixel_x < TEXT_START_X + 4 * CHAR_WIDTH &&
                            pixel_y >= TEXT_START_Y && pixel_y < TEXT_START_Y + CHAR_HEIGHT);

// 右半屏左上角区域：用于分屏模式右半屏
wire in_text_region_right_orig = (pixel_x >= 640 + TEXT_START_X && pixel_x < 640 + TEXT_START_X + 8 * CHAR_WIDTH &&
                                  pixel_y >= TEXT_START_Y && pixel_y < TEXT_START_Y + CHAR_HEIGHT);

wire in_text_region_right_mwb = (pixel_x >= 640 + TEXT_START_X && pixel_x < 640 + TEXT_START_X + 3 * CHAR_WIDTH &&
                                 pixel_y >= TEXT_START_Y && pixel_y < TEXT_START_Y + CHAR_HEIGHT);

wire in_text_region_right_awb = (pixel_x >= 640 + TEXT_START_X && pixel_x < 640 + TEXT_START_X + 3 * CHAR_WIDTH &&
                                 pixel_y >= TEXT_START_Y && pixel_y < TEXT_START_Y + CHAR_HEIGHT);

wire in_text_region_right_dim = (pixel_x >= 640 + TEXT_START_X && pixel_x < 640 + TEXT_START_X + 3 * CHAR_WIDTH &&
                                 pixel_y >= TEXT_START_Y && pixel_y < TEXT_START_Y + CHAR_HEIGHT);

wire in_text_region_right_denoise = (pixel_x >= 640 + TEXT_START_X && pixel_x < 640 + TEXT_START_X + 7 * CHAR_WIDTH &&
                                     pixel_y >= TEXT_START_Y && pixel_y < TEXT_START_Y + CHAR_HEIGHT);

wire in_text_region_right_comb = (pixel_x >= 640 + TEXT_START_X && pixel_x < 640 + TEXT_START_X + 4 * CHAR_WIDTH &&
                                 pixel_y >= TEXT_START_Y && pixel_y < TEXT_START_Y + CHAR_HEIGHT);

// 计算字符位置
wire [10:0] char_x_orig = pixel_x - TEXT_START_X;
wire [10:0] char_x_mwb = pixel_x - TEXT_START_X;
wire [10:0] char_x_awb = pixel_x - TEXT_START_X;
wire [10:0] char_x_dim = pixel_x - TEXT_START_X;
wire [10:0] char_x_denoise = pixel_x - TEXT_START_X;
wire [10:0] char_x_comb = pixel_x - TEXT_START_X;
wire [10:0] char_x_right_orig = pixel_x - (640 + TEXT_START_X);
wire [10:0] char_x_right_mwb = pixel_x - (640 + TEXT_START_X);
wire [10:0] char_x_right_awb = pixel_x - (640 + TEXT_START_X);
wire [10:0] char_x_right_dim = pixel_x - (640 + TEXT_START_X);
wire [10:0] char_x_right_denoise = pixel_x - (640 + TEXT_START_X);
wire [10:0] char_x_right_comb = pixel_x - (640 + TEXT_START_X);
wire [10:0] char_y = pixel_y - TEXT_START_Y;

// 当前字符索引和字符内位置
wire [3:0] char_index_orig = char_x_orig[6:3];   // 除以8，得到第几个字符
wire [2:0] char_bit_x_orig = char_x_orig[2:0];   // 字符内X位置

wire [3:0] char_index_mwb = char_x_mwb[6:3];
wire [2:0] char_bit_x_mwb = char_x_mwb[2:0];

wire [3:0] char_index_awb = char_x_awb[6:3];
wire [2:0] char_bit_x_awb = char_x_awb[2:0];

wire [3:0] char_index_dim = char_x_dim[6:3];
wire [2:0] char_bit_x_dim = char_x_dim[2:0];

wire [3:0] char_index_denoise = char_x_denoise[6:3];
wire [2:0] char_bit_x_denoise = char_x_denoise[2:0];

wire [3:0] char_index_comb = char_x_comb[6:3];
wire [2:0] char_bit_x_comb = char_x_comb[2:0];

wire [3:0] char_index_right_orig = char_x_right_orig[6:3];
wire [2:0] char_bit_x_right_orig = char_x_right_orig[2:0];

wire [3:0] char_index_right_mwb = char_x_right_mwb[6:3];
wire [2:0] char_bit_x_right_mwb = char_x_right_mwb[2:0];

wire [3:0] char_index_right_awb = char_x_right_awb[6:3];
wire [2:0] char_bit_x_right_awb = char_x_right_awb[2:0];

wire [3:0] char_index_right_dim = char_x_right_dim[6:3];
wire [2:0] char_bit_x_right_dim = char_x_right_dim[2:0];

wire [3:0] char_index_right_denoise = char_x_right_denoise[6:3];
wire [2:0] char_bit_x_right_denoise = char_x_right_denoise[2:0];

wire [3:0] char_index_right_comb = char_x_right_comb[6:3];
wire [2:0] char_bit_x_right_comb = char_x_right_comb[2:0];

wire [3:0] char_bit_y = char_y[3:0];             

// 字符ROM数据
wire [7:0] char_rom_orig;
wire [7:0] char_rom_mwb;
wire [7:0] char_rom_awb;
wire [7:0] char_rom_dim;
wire [7:0] char_rom_denoise;
wire [7:0] char_rom_comb;
wire [7:0] char_rom_right_orig;
wire [7:0] char_rom_right_mwb;
wire [7:0] char_rom_right_awb;
wire [7:0] char_rom_right_dim;
wire [7:0] char_rom_right_denoise;
wire [7:0] char_rom_right_comb;


char_rom_original u_char_rom_orig (
    .char_index(char_index_orig),
    .char_line(char_bit_y),
    .char_data(char_rom_orig)
);

char_rom_mwb u_char_rom_mwb (
    .char_index(char_index_mwb),
    .char_line(char_bit_y),
    .char_data(char_rom_mwb)
);

char_rom_awb u_char_rom_awb (
    .char_index(char_index_awb),
    .char_line(char_bit_y),
    .char_data(char_rom_awb)
);

char_rom_dim u_char_rom_dim (
    .char_index(char_index_dim),
    .char_line(char_bit_y),
    .char_data(char_rom_dim)
);

char_rom_denoise u_char_rom_denoise (
    .char_index(char_index_denoise),
    .char_line(char_bit_y),
    .char_data(char_rom_denoise)
);

char_rom_comb u_char_rom_comb (
    .char_index(char_index_comb),
    .char_line(char_bit_y),
    .char_data(char_rom_comb)
);

// 右边屏幕的字符ROM
char_rom_original u_char_rom_right_orig (
    .char_index(char_index_right_orig),
    .char_line(char_bit_y),
    .char_data(char_rom_right_orig)
);

char_rom_mwb u_char_rom_right_mwb (
    .char_index(char_index_right_mwb),
    .char_line(char_bit_y),
    .char_data(char_rom_right_mwb)
);

char_rom_awb u_char_rom_right_awb (
    .char_index(char_index_right_awb),
    .char_line(char_bit_y),
    .char_data(char_rom_right_awb)
);

char_rom_dim u_char_rom_right_dim (
    .char_index(char_index_right_dim),
    .char_line(char_bit_y),
    .char_data(char_rom_right_dim)
);

char_rom_denoise u_char_rom_right_denoise (
    .char_index(char_index_right_denoise),
    .char_line(char_bit_y),
    .char_data(char_rom_right_denoise)
);

char_rom_comb u_char_rom_right_comb (
    .char_index(char_index_right_comb),
    .char_line(char_bit_y),
    .char_data(char_rom_right_comb)
);


wire char_pixel_orig = in_text_region_orig && char_rom_orig[7 - char_bit_x_orig];
wire char_pixel_mwb = in_text_region_mwb && char_rom_mwb[7 - char_bit_x_mwb];
wire char_pixel_awb = in_text_region_awb && char_rom_awb[7 - char_bit_x_awb];
wire char_pixel_dim = in_text_region_dim && char_rom_dim[7 - char_bit_x_dim];
wire char_pixel_denoise = in_text_region_denoise && char_rom_denoise[7 - char_bit_x_denoise];
wire char_pixel_comb = in_text_region_comb && char_rom_comb[7 - char_bit_x_comb];
wire char_pixel_right_orig = in_text_region_right_orig && char_rom_right_orig[7 - char_bit_x_right_orig];
wire char_pixel_right_mwb = in_text_region_right_mwb && char_rom_right_mwb[7 - char_bit_x_right_mwb];
wire char_pixel_right_awb = in_text_region_right_awb && char_rom_right_awb[7 - char_bit_x_right_awb];
wire char_pixel_right_dim = in_text_region_right_dim && char_rom_right_dim[7 - char_bit_x_right_dim];
wire char_pixel_right_denoise = in_text_region_right_denoise && char_rom_right_denoise[7 - char_bit_x_right_denoise];
wire char_pixel_right_comb = in_text_region_right_comb && char_rom_right_comb[7 - char_bit_x_right_comb];


wire is_split_mode = display_mode[7];
wire [2:0] left_mode_val = display_mode[6:4];
wire [2:0] right_mode_val = display_mode[3:1];
wire [2:0] full_mode_val = display_mode[2:0];


wire [2:0] current_left_mode = is_split_mode ? left_mode_val : full_mode_val;
wire [2:0] current_right_mode = right_mode_val;

// 全屏模式下根据full_mode_val选择显示的文字
// Mode 1: "Original" 
// Mode 2: "MWB" 
// Mode 3: "AWB" 
// Mode 4: "Dim" 
// Mode 5: "Denoise" 
// Mode 6: "Comb" 

wire show_fullscreen = !is_split_mode && 
                       ((current_left_mode == 3'd1 && char_pixel_orig) ||    // Original
                        (current_left_mode == 3'd2 && char_pixel_mwb) ||     // MWB
                        (current_left_mode == 3'd3 && char_pixel_awb) ||     // AWB
                        (current_left_mode == 3'd4 && char_pixel_dim) ||     // Dim
                        (current_left_mode == 3'd5 && char_pixel_denoise) || // Denoise
                        (current_left_mode == 3'd6 && char_pixel_comb));     // Comb


wire show_split_left = is_split_mode && (pixel_x < 11'd640) &&
                       ((current_left_mode == 3'd1 && char_pixel_orig) ||    // Original
                        (current_left_mode == 3'd2 && char_pixel_mwb) ||     // MWB
                        (current_left_mode == 3'd3 && char_pixel_awb) ||     // AWB
                        (current_left_mode == 3'd4 && char_pixel_dim) ||     // Dim
                        (current_left_mode == 3'd5 && char_pixel_denoise) || // Denoise
                        (current_left_mode == 3'd6 && char_pixel_comb));     // Comb

wire show_split_right = is_split_mode && (pixel_x >= 11'd640) &&
                        ((current_right_mode == 3'd1 && char_pixel_right_orig) ||    // Original
                         (current_right_mode == 3'd2 && char_pixel_right_mwb) ||     // MWB
                         (current_right_mode == 3'd3 && char_pixel_right_awb) ||     // AWB
                         (current_right_mode == 3'd4 && char_pixel_right_dim) ||     // Dim
                         (current_right_mode == 3'd5 && char_pixel_right_denoise) || // Denoise
                         (current_right_mode == 3'd6 && char_pixel_right_comb));     // Comb

wire text_overlay = osd_text_enable && (show_fullscreen || show_split_left || show_split_right);


localparam GRID_SPACING_5MM = 11'd64;   
localparam GRID_SPACING_10MM = 11'd128; 
localparam GRID_LINE_WIDTH = 11'd1;     


localparam CROSS_CENTER_X = IMG_WIDTH / 2;  
localparam CROSS_CENTER_Y = IMG_HEIGHT / 2;  
localparam CROSS_ARM_LENGTH = 11'd15;       
localparam CROSS_LINE_WIDTH = 11'd3;         

wire [10:0] grid_spacing = grid_size ? GRID_SPACING_10MM : GRID_SPACING_5MM;


wire on_vertical_grid = grid_enable && ((pixel_x % grid_spacing) < GRID_LINE_WIDTH);
wire on_horizontal_grid = grid_enable && ((pixel_y % grid_spacing) < GRID_LINE_WIDTH);
wire on_grid = on_vertical_grid || on_horizontal_grid;


wire on_horizontal_cross = cross_enable && 
                           (pixel_y >= (CROSS_CENTER_Y - CROSS_LINE_WIDTH/2)) && 
                           (pixel_y <= (CROSS_CENTER_Y + CROSS_LINE_WIDTH/2)) &&
                           (pixel_x >= (CROSS_CENTER_X - CROSS_ARM_LENGTH)) && 
                           (pixel_x <= (CROSS_CENTER_X + CROSS_ARM_LENGTH));


wire on_vertical_cross = cross_enable && 
                         (pixel_x >= (CROSS_CENTER_X - CROSS_LINE_WIDTH/2)) && 
                         (pixel_x <= (CROSS_CENTER_X + CROSS_LINE_WIDTH/2)) &&
                         (pixel_y >= (CROSS_CENTER_Y - CROSS_ARM_LENGTH)) && 
                         (pixel_y <= (CROSS_CENTER_Y + CROSS_ARM_LENGTH));

wire on_crosshair = on_horizontal_cross || on_vertical_cross;


wire measurement_overlay = on_grid || on_crosshair;


wire [7:0] overlay_r, overlay_g, overlay_b;
assign overlay_r = (overlay_color == 2'd0) ? 8'd255 :  
                   (overlay_color == 2'd1) ? 8'd0   :  
                   (overlay_color == 2'd2) ? 8'd255 : 8'd255;  

assign overlay_g = (overlay_color == 2'd0) ? 8'd255 :  
                   (overlay_color == 2'd1) ? 8'd255 :  
                   (overlay_color == 2'd2) ? 8'd0   : 8'd255;  

assign overlay_b = (overlay_color == 2'd0) ? 8'd255 :  
                   (overlay_color == 2'd1) ? 8'd0   :  
                   (overlay_color == 2'd2) ? 8'd0   : 8'd255;  

// 叠加文字、网格和十字线
always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        out_vsync <= 1'b0;
        out_href <= 1'b0;
        out_r <= 8'd0;
        out_g <= 8'd0;
        out_b <= 8'd0;
    end else begin
        out_vsync <= in_vsync;
        out_href <= in_href;
        
        if (text_overlay) begin
            
            out_r <= 8'd255;
            out_g <= 8'd255;
            out_b <= 8'd255;
        end else if (measurement_overlay) begin
            
            out_r <= overlay_r;
            out_g <= overlay_g;
            out_b <= overlay_b;
        end else begin
           
            out_r <= in_r;
            out_g <= in_g;
            out_b <= in_b;
        end
    end
end

endmodule


//=============================================================================
// 字符ROM：存储 "Original" 
//=============================================================================
module char_rom_original
(
    input       [3:0]   char_index,   
    input       [3:0]   char_line,    
    output reg  [7:0]   char_data     
);

// 简化的8x16点阵字体
// 字符：O r i g i n a l
always @(*) begin
    case ({char_index, char_line})
        // 'O' - 字符O
        {4'd0, 4'd0}:  char_data = 8'b00000000;
        {4'd0, 4'd1}:  char_data = 8'b00000000;
        {4'd0, 4'd2}:  char_data = 8'b00111100;
        {4'd0, 4'd3}:  char_data = 8'b01100110;
        {4'd0, 4'd4}:  char_data = 8'b01100110;
        {4'd0, 4'd5}:  char_data = 8'b01100110;
        {4'd0, 4'd6}:  char_data = 8'b01100110;
        {4'd0, 4'd7}:  char_data = 8'b01100110;
        {4'd0, 4'd8}:  char_data = 8'b01100110;
        {4'd0, 4'd9}:  char_data = 8'b01100110;
        {4'd0, 4'd10}: char_data = 8'b01100110;
        {4'd0, 4'd11}: char_data = 8'b00111100;
        {4'd0, 4'd12}: char_data = 8'b00000000;
        {4'd0, 4'd13}: char_data = 8'b00000000;
        {4'd0, 4'd14}: char_data = 8'b00000000;
        {4'd0, 4'd15}: char_data = 8'b00000000;
        
        // 'r' - 字符1
        {4'd1, 4'd0}:  char_data = 8'b00000000;
        {4'd1, 4'd1}:  char_data = 8'b00000000;
        {4'd1, 4'd2}:  char_data = 8'b00000000;
        {4'd1, 4'd3}:  char_data = 8'b00000000;
        {4'd1, 4'd4}:  char_data = 8'b00000000;
        {4'd1, 4'd5}:  char_data = 8'b01011100;
        {4'd1, 4'd6}:  char_data = 8'b01100010;
        {4'd1, 4'd7}:  char_data = 8'b01100000;
        {4'd1, 4'd8}:  char_data = 8'b01100000;
        {4'd1, 4'd9}:  char_data = 8'b01100000;
        {4'd1, 4'd10}: char_data = 8'b01100000;
        {4'd1, 4'd11}: char_data = 8'b01100000;
        {4'd1, 4'd12}: char_data = 8'b00000000;
        {4'd1, 4'd13}: char_data = 8'b00000000;
        {4'd1, 4'd14}: char_data = 8'b00000000;
        {4'd1, 4'd15}: char_data = 8'b00000000;
        
        // 'i' - 字符2
        {4'd2, 4'd0}:  char_data = 8'b00000000;
        {4'd2, 4'd1}:  char_data = 8'b00000000;
        {4'd2, 4'd2}:  char_data = 8'b00011000;
        {4'd2, 4'd3}:  char_data = 8'b00011000;
        {4'd2, 4'd4}:  char_data = 8'b00000000;
        {4'd2, 4'd5}:  char_data = 8'b00011000;
        {4'd2, 4'd6}:  char_data = 8'b00011000;
        {4'd2, 4'd7}:  char_data = 8'b00011000;
        {4'd2, 4'd8}:  char_data = 8'b00011000;
        {4'd2, 4'd9}:  char_data = 8'b00011000;
        {4'd2, 4'd10}: char_data = 8'b00011000;
        {4'd2, 4'd11}: char_data = 8'b00011000;
        {4'd2, 4'd12}: char_data = 8'b00000000;
        {4'd2, 4'd13}: char_data = 8'b00000000;
        {4'd2, 4'd14}: char_data = 8'b00000000;
        {4'd2, 4'd15}: char_data = 8'b00000000;
        
        // 'g' - 字符3
        {4'd3, 4'd0}:  char_data = 8'b00000000;
        {4'd3, 4'd1}:  char_data = 8'b00000000;
        {4'd3, 4'd2}:  char_data = 8'b00000000;
        {4'd3, 4'd3}:  char_data = 8'b00000000;
        {4'd3, 4'd4}:  char_data = 8'b00000000;
        {4'd3, 4'd5}:  char_data = 8'b00111100;
        {4'd3, 4'd6}:  char_data = 8'b01100110;
        {4'd3, 4'd7}:  char_data = 8'b01100110;
        {4'd3, 4'd8}:  char_data = 8'b01100110;
        {4'd3, 4'd9}:  char_data = 8'b00111110;
        {4'd3, 4'd10}: char_data = 8'b00000110;
        {4'd3, 4'd11}: char_data = 8'b01100110;
        {4'd3, 4'd12}: char_data = 8'b00111100;
        {4'd3, 4'd13}: char_data = 8'b00000000;
        {4'd3, 4'd14}: char_data = 8'b00000000;
        {4'd3, 4'd15}: char_data = 8'b00000000;
        
        // 'i' - 字符4 
        {4'd4, 4'd0}:  char_data = 8'b00000000;
        {4'd4, 4'd1}:  char_data = 8'b00000000;
        {4'd4, 4'd2}:  char_data = 8'b00011000;
        {4'd4, 4'd3}:  char_data = 8'b00011000;
        {4'd4, 4'd4}:  char_data = 8'b00000000;
        {4'd4, 4'd5}:  char_data = 8'b00011000;
        {4'd4, 4'd6}:  char_data = 8'b00011000;
        {4'd4, 4'd7}:  char_data = 8'b00011000;
        {4'd4, 4'd8}:  char_data = 8'b00011000;
        {4'd4, 4'd9}:  char_data = 8'b00011000;
        {4'd4, 4'd10}: char_data = 8'b00011000;
        {4'd4, 4'd11}: char_data = 8'b00011000;
        {4'd4, 4'd12}: char_data = 8'b00000000;
        {4'd4, 4'd13}: char_data = 8'b00000000;
        {4'd4, 4'd14}: char_data = 8'b00000000;
        {4'd4, 4'd15}: char_data = 8'b00000000;
        
        // 'n' - 字符5
        {4'd5, 4'd0}:  char_data = 8'b00000000;
        {4'd5, 4'd1}:  char_data = 8'b00000000;
        {4'd5, 4'd2}:  char_data = 8'b00000000;
        {4'd5, 4'd3}:  char_data = 8'b00000000;
        {4'd5, 4'd4}:  char_data = 8'b00000000;
        {4'd5, 4'd5}:  char_data = 8'b01011100;
        {4'd5, 4'd6}:  char_data = 8'b01100110;
        {4'd5, 4'd7}:  char_data = 8'b01100110;
        {4'd5, 4'd8}:  char_data = 8'b01100110;
        {4'd5, 4'd9}:  char_data = 8'b01100110;
        {4'd5, 4'd10}: char_data = 8'b01100110;
        {4'd5, 4'd11}: char_data = 8'b01100110;
        {4'd5, 4'd12}: char_data = 8'b00000000;
        {4'd5, 4'd13}: char_data = 8'b00000000;
        {4'd5, 4'd14}: char_data = 8'b00000000;
        {4'd5, 4'd15}: char_data = 8'b00000000;
        
        // 'a' - 字符6
        {4'd6, 4'd0}:  char_data = 8'b00000000;
        {4'd6, 4'd1}:  char_data = 8'b00000000;
        {4'd6, 4'd2}:  char_data = 8'b00000000;
        {4'd6, 4'd3}:  char_data = 8'b00000000;
        {4'd6, 4'd4}:  char_data = 8'b00000000;
        {4'd6, 4'd5}:  char_data = 8'b00111100;
        {4'd6, 4'd6}:  char_data = 8'b01100110;
        {4'd6, 4'd7}:  char_data = 8'b00000110;
        {4'd6, 4'd8}:  char_data = 8'b00111110;
        {4'd6, 4'd9}:  char_data = 8'b01100110;
        {4'd6, 4'd10}: char_data = 8'b01100110;
        {4'd6, 4'd11}: char_data = 8'b00111110;
        {4'd6, 4'd12}: char_data = 8'b00000000;
        {4'd6, 4'd13}: char_data = 8'b00000000;
        {4'd6, 4'd14}: char_data = 8'b00000000;
        {4'd6, 4'd15}: char_data = 8'b00000000;
        
        // 'l' - 字符7
        {4'd7, 4'd0}:  char_data = 8'b00000000;
        {4'd7, 4'd1}:  char_data = 8'b00000000;
        {4'd7, 4'd2}:  char_data = 8'b00011000;
        {4'd7, 4'd3}:  char_data = 8'b00011000;
        {4'd7, 4'd4}:  char_data = 8'b00011000;
        {4'd7, 4'd5}:  char_data = 8'b00011000;
        {4'd7, 4'd6}:  char_data = 8'b00011000;
        {4'd7, 4'd7}:  char_data = 8'b00011000;
        {4'd7, 4'd8}:  char_data = 8'b00011000;
        {4'd7, 4'd9}:  char_data = 8'b00011000;
        {4'd7, 4'd10}: char_data = 8'b00011000;
        {4'd7, 4'd11}: char_data = 8'b00001100;
        {4'd7, 4'd12}: char_data = 8'b00000000;
        {4'd7, 4'd13}: char_data = 8'b00000000;
        {4'd7, 4'd14}: char_data = 8'b00000000;
        {4'd7, 4'd15}: char_data = 8'b00000000;
        
        default: char_data = 8'b00000000;
    endcase
end

endmodule


//=============================================================================
// 字符ROM：存储 "AWB" (3个字符)
//=============================================================================
module char_rom_awb
(
    input       [3:0]   char_index,   
    input       [3:0]   char_line,    
    output reg  [7:0]   char_data     
);

// 字符：A W B
always @(*) begin
    case ({char_index, char_line})
        // 'A' - 字符0
        {4'd0, 4'd0}:  char_data = 8'b00000000;
        {4'd0, 4'd1}:  char_data = 8'b00000000;
        {4'd0, 4'd2}:  char_data = 8'b00111100;
        {4'd0, 4'd3}:  char_data = 8'b01100110;
        {4'd0, 4'd4}:  char_data = 8'b01100110;
        {4'd0, 4'd5}:  char_data = 8'b01100110;
        {4'd0, 4'd6}:  char_data = 8'b01111110;
        {4'd0, 4'd7}:  char_data = 8'b01100110;
        {4'd0, 4'd8}:  char_data = 8'b01100110;
        {4'd0, 4'd9}:  char_data = 8'b01100110;
        {4'd0, 4'd10}: char_data = 8'b01100110;
        {4'd0, 4'd11}: char_data = 8'b01100110;
        {4'd0, 4'd12}: char_data = 8'b00000000;
        {4'd0, 4'd13}: char_data = 8'b00000000;
        {4'd0, 4'd14}: char_data = 8'b00000000;
        {4'd0, 4'd15}: char_data = 8'b00000000;
        
        // 'W' - 字符1
        {4'd1, 4'd0}:  char_data = 8'b00000000;
        {4'd1, 4'd1}:  char_data = 8'b00000000;
        {4'd1, 4'd2}:  char_data = 8'b01100110;
        {4'd1, 4'd3}:  char_data = 8'b01100110;
        {4'd1, 4'd4}:  char_data = 8'b01100110;
        {4'd1, 4'd5}:  char_data = 8'b01100110;
        {4'd1, 4'd6}:  char_data = 8'b01100110;
        {4'd1, 4'd7}:  char_data = 8'b01101010;
        {4'd1, 4'd8}:  char_data = 8'b01101010;
        {4'd1, 4'd9}:  char_data = 8'b01111110;
        {4'd1, 4'd10}: char_data = 8'b01111110;
        {4'd1, 4'd11}: char_data = 8'b01100110;
        {4'd1, 4'd12}: char_data = 8'b00000000;
        {4'd1, 4'd13}: char_data = 8'b00000000;
        {4'd1, 4'd14}: char_data = 8'b00000000;
        {4'd1, 4'd15}: char_data = 8'b00000000;
        
        // 'B' - 字符2
        {4'd2, 4'd0}:  char_data = 8'b00000000;
        {4'd2, 4'd1}:  char_data = 8'b00000000;
        {4'd2, 4'd2}:  char_data = 8'b01111100;
        {4'd2, 4'd3}:  char_data = 8'b01100110;
        {4'd2, 4'd4}:  char_data = 8'b01100110;
        {4'd2, 4'd5}:  char_data = 8'b01100110;
        {4'd2, 4'd6}:  char_data = 8'b01111100;
        {4'd2, 4'd7}:  char_data = 8'b01100110;
        {4'd2, 4'd8}:  char_data = 8'b01100110;
        {4'd2, 4'd9}:  char_data = 8'b01100110;
        {4'd2, 4'd10}: char_data = 8'b01100110;
        {4'd2, 4'd11}: char_data = 8'b01111100;
        {4'd2, 4'd12}: char_data = 8'b00000000;
        {4'd2, 4'd13}: char_data = 8'b00000000;
        {4'd2, 4'd14}: char_data = 8'b00000000;
        {4'd2, 4'd15}: char_data = 8'b00000000;
        
        default: char_data = 8'b00000000;
    endcase
end

endmodule


//=============================================================================
// 字符ROM：存储 "MWB" (3个字符)
//=============================================================================
module char_rom_mwb
(
    input       [3:0]   char_index,   
    input       [3:0]   char_line,    
    output reg  [7:0]   char_data     
);

// 字符：M W B
always @(*) begin
    case ({char_index, char_line})
        // 'M' - 字符0
        {4'd0, 4'd0}:  char_data = 8'b00000000;
        {4'd0, 4'd1}:  char_data = 8'b00000000;
        {4'd0, 4'd2}:  char_data = 8'b01100110;
        {4'd0, 4'd3}:  char_data = 8'b01111110;
        {4'd0, 4'd4}:  char_data = 8'b01111110;
        {4'd0, 4'd5}:  char_data = 8'b01101010;
        {4'd0, 4'd6}:  char_data = 8'b01100010;
        {4'd0, 4'd7}:  char_data = 8'b01100010;
        {4'd0, 4'd8}:  char_data = 8'b01100010;
        {4'd0, 4'd9}:  char_data = 8'b01100010;
        {4'd0, 4'd10}: char_data = 8'b01100010;
        {4'd0, 4'd11}: char_data = 8'b01100010;
        {4'd0, 4'd12}: char_data = 8'b00000000;
        {4'd0, 4'd13}: char_data = 8'b00000000;
        {4'd0, 4'd14}: char_data = 8'b00000000;
        {4'd0, 4'd15}: char_data = 8'b00000000;
        
        // 'W' - 字符1
        {4'd1, 4'd0}:  char_data = 8'b00000000;
        {4'd1, 4'd1}:  char_data = 8'b00000000;
        {4'd1, 4'd2}:  char_data = 8'b01100110;
        {4'd1, 4'd3}:  char_data = 8'b01100110;
        {4'd1, 4'd4}:  char_data = 8'b01100110;
        {4'd1, 4'd5}:  char_data = 8'b01100110;
        {4'd1, 4'd6}:  char_data = 8'b01100110;
        {4'd1, 4'd7}:  char_data = 8'b01101010;
        {4'd1, 4'd8}:  char_data = 8'b01101010;
        {4'd1, 4'd9}:  char_data = 8'b01111110;
        {4'd1, 4'd10}: char_data = 8'b01111110;
        {4'd1, 4'd11}: char_data = 8'b01100110;
        {4'd1, 4'd12}: char_data = 8'b00000000;
        {4'd1, 4'd13}: char_data = 8'b00000000;
        {4'd1, 4'd14}: char_data = 8'b00000000;
        {4'd1, 4'd15}: char_data = 8'b00000000;
        
        // 'B' - 字符2
        {4'd2, 4'd0}:  char_data = 8'b00000000;
        {4'd2, 4'd1}:  char_data = 8'b00000000;
        {4'd2, 4'd2}:  char_data = 8'b01111100;
        {4'd2, 4'd3}:  char_data = 8'b01100110;
        {4'd2, 4'd4}:  char_data = 8'b01100110;
        {4'd2, 4'd5}:  char_data = 8'b01100110;
        {4'd2, 4'd6}:  char_data = 8'b01111100;
        {4'd2, 4'd7}:  char_data = 8'b01100110;
        {4'd2, 4'd8}:  char_data = 8'b01100110;
        {4'd2, 4'd9}:  char_data = 8'b01100110;
        {4'd2, 4'd10}: char_data = 8'b01100110;
        {4'd2, 4'd11}: char_data = 8'b01111100;
        {4'd2, 4'd12}: char_data = 8'b00000000;
        {4'd2, 4'd13}: char_data = 8'b00000000;
        {4'd2, 4'd14}: char_data = 8'b00000000;
        {4'd2, 4'd15}: char_data = 8'b00000000;
        
        default: char_data = 8'b00000000;
    endcase
end

endmodule



module char_rom_denoise
(
    input       [3:0]   char_index,   
    input       [3:0]   char_line,    
    output reg  [7:0]   char_data     
);

// 简化的8x16点阵字体
// 字符：D e n o i s e
always @(*) begin
    case ({char_index, char_line})
        // 'D' - 字符0
        {4'd0, 4'd0}:  char_data = 8'b00000000;
        {4'd0, 4'd1}:  char_data = 8'b00000000;
        {4'd0, 4'd2}:  char_data = 8'b01111000;
        {4'd0, 4'd3}:  char_data = 8'b01100110;
        {4'd0, 4'd4}:  char_data = 8'b01100110;
        {4'd0, 4'd5}:  char_data = 8'b01100110;
        {4'd0, 4'd6}:  char_data = 8'b01100110;
        {4'd0, 4'd7}:  char_data = 8'b01100110;
        {4'd0, 4'd8}:  char_data = 8'b01100110;
        {4'd0, 4'd9}:  char_data = 8'b01100110;
        {4'd0, 4'd10}: char_data = 8'b01100110;
        {4'd0, 4'd11}: char_data = 8'b01111000;
        {4'd0, 4'd12}: char_data = 8'b00000000;
        {4'd0, 4'd13}: char_data = 8'b00000000;
        {4'd0, 4'd14}: char_data = 8'b00000000;
        {4'd0, 4'd15}: char_data = 8'b00000000;
        
        // 'e' - 字符1
        {4'd1, 4'd0}:  char_data = 8'b00000000;
        {4'd1, 4'd1}:  char_data = 8'b00000000;
        {4'd1, 4'd2}:  char_data = 8'b00000000;
        {4'd1, 4'd3}:  char_data = 8'b00000000;
        {4'd1, 4'd4}:  char_data = 8'b00111100;
        {4'd1, 4'd5}:  char_data = 8'b01100110;
        {4'd1, 4'd6}:  char_data = 8'b01100110;
        {4'd1, 4'd7}:  char_data = 8'b01111110;
        {4'd1, 4'd8}:  char_data = 8'b01100000;
        {4'd1, 4'd9}:  char_data = 8'b01100000;
        {4'd1, 4'd10}: char_data = 8'b01100110;
        {4'd1, 4'd11}: char_data = 8'b00111100;
        {4'd1, 4'd12}: char_data = 8'b00000000;
        {4'd1, 4'd13}: char_data = 8'b00000000;
        {4'd1, 4'd14}: char_data = 8'b00000000;
        {4'd1, 4'd15}: char_data = 8'b00000000;
        
        // 'n' - 字符2
        {4'd2, 4'd0}:  char_data = 8'b00000000;
        {4'd2, 4'd1}:  char_data = 8'b00000000;
        {4'd2, 4'd2}:  char_data = 8'b00000000;
        {4'd2, 4'd3}:  char_data = 8'b00000000;
        {4'd2, 4'd4}:  char_data = 8'b01011100;
        {4'd2, 4'd5}:  char_data = 8'b01100110;
        {4'd2, 4'd6}:  char_data = 8'b01100110;
        {4'd2, 4'd7}:  char_data = 8'b01100110;
        {4'd2, 4'd8}:  char_data = 8'b01100110;
        {4'd2, 4'd9}:  char_data = 8'b01100110;
        {4'd2, 4'd10}: char_data = 8'b01100110;
        {4'd2, 4'd11}: char_data = 8'b01100110;
        {4'd2, 4'd12}: char_data = 8'b00000000;
        {4'd2, 4'd13}: char_data = 8'b00000000;
        {4'd2, 4'd14}: char_data = 8'b00000000;
        {4'd2, 4'd15}: char_data = 8'b00000000;
        
        // 'o' - 字符3
        {4'd3, 4'd0}:  char_data = 8'b00000000;
        {4'd3, 4'd1}:  char_data = 8'b00000000;
        {4'd3, 4'd2}:  char_data = 8'b00000000;
        {4'd3, 4'd3}:  char_data = 8'b00000000;
        {4'd3, 4'd4}:  char_data = 8'b00111100;
        {4'd3, 4'd5}:  char_data = 8'b01100110;
        {4'd3, 4'd6}:  char_data = 8'b01100110;
        {4'd3, 4'd7}:  char_data = 8'b01100110;
        {4'd3, 4'd8}:  char_data = 8'b01100110;
        {4'd3, 4'd9}:  char_data = 8'b01100110;
        {4'd3, 4'd10}: char_data = 8'b01100110;
        {4'd3, 4'd11}: char_data = 8'b00111100;
        {4'd3, 4'd12}: char_data = 8'b00000000;
        {4'd3, 4'd13}: char_data = 8'b00000000;
        {4'd3, 4'd14}: char_data = 8'b00000000;
        {4'd3, 4'd15}: char_data = 8'b00000000;
        
        // 'i' - 字符4
        {4'd4, 4'd0}:  char_data = 8'b00000000;
        {4'd4, 4'd1}:  char_data = 8'b00000000;
        {4'd4, 4'd2}:  char_data = 8'b00011000;
        {4'd4, 4'd3}:  char_data = 8'b00000000;
        {4'd4, 4'd4}:  char_data = 8'b00111000;
        {4'd4, 4'd5}:  char_data = 8'b00011000;
        {4'd4, 4'd6}:  char_data = 8'b00011000;
        {4'd4, 4'd7}:  char_data = 8'b00011000;
        {4'd4, 4'd8}:  char_data = 8'b00011000;
        {4'd4, 4'd9}:  char_data = 8'b00011000;
        {4'd4, 4'd10}: char_data = 8'b00011000;
        {4'd4, 4'd11}: char_data = 8'b00111100;
        {4'd4, 4'd12}: char_data = 8'b00000000;
        {4'd4, 4'd13}: char_data = 8'b00000000;
        {4'd4, 4'd14}: char_data = 8'b00000000;
        {4'd4, 4'd15}: char_data = 8'b00000000;
        
        // 's' - 字符5
        {4'd5, 4'd0}:  char_data = 8'b00000000;
        {4'd5, 4'd1}:  char_data = 8'b00000000;
        {4'd5, 4'd2}:  char_data = 8'b00000000;
        {4'd5, 4'd3}:  char_data = 8'b00000000;
        {4'd5, 4'd4}:  char_data = 8'b00111100;
        {4'd5, 4'd5}:  char_data = 8'b01100110;
        {4'd5, 4'd6}:  char_data = 8'b01100000;
        {4'd5, 4'd7}:  char_data = 8'b00111100;
        {4'd5, 4'd8}:  char_data = 8'b00000110;
        {4'd5, 4'd9}:  char_data = 8'b00000110;
        {4'd5, 4'd10}: char_data = 8'b01100110;
        {4'd5, 4'd11}: char_data = 8'b00111100;
        {4'd5, 4'd12}: char_data = 8'b00000000;
        {4'd5, 4'd13}: char_data = 8'b00000000;
        {4'd5, 4'd14}: char_data = 8'b00000000;
        {4'd5, 4'd15}: char_data = 8'b00000000;
        
        // 'e' - 字符6
        {4'd6, 4'd0}:  char_data = 8'b00000000;
        {4'd6, 4'd1}:  char_data = 8'b00000000;
        {4'd6, 4'd2}:  char_data = 8'b00000000;
        {4'd6, 4'd3}:  char_data = 8'b00000000;
        {4'd6, 4'd4}:  char_data = 8'b00111100;
        {4'd6, 4'd5}:  char_data = 8'b01100110;
        {4'd6, 4'd6}:  char_data = 8'b01100110;
        {4'd6, 4'd7}:  char_data = 8'b01111110;
        {4'd6, 4'd8}:  char_data = 8'b01100000;
        {4'd6, 4'd9}:  char_data = 8'b01100000;
        {4'd6, 4'd10}: char_data = 8'b01100110;
        {4'd6, 4'd11}: char_data = 8'b00111100;
        {4'd6, 4'd12}: char_data = 8'b00000000;
        {4'd6, 4'd13}: char_data = 8'b00000000;
        {4'd6, 4'd14}: char_data = 8'b00000000;
        {4'd6, 4'd15}: char_data = 8'b00000000;
        
        default: char_data = 8'b00000000;
    endcase
end

endmodule


//=============================================================================
// 字符ROM：存储 "Dim" (3个字符) - 消光模式
//=============================================================================
module char_rom_dim
(
    input       [3:0]   char_index,   
    input       [3:0]   char_line,    
    output reg  [7:0]   char_data     
);

// 8x16点阵字体 - Dim
always @(*) begin
    case ({char_index, char_line})
        // 'D' - 字符0
        {4'd0, 4'd0}:  char_data = 8'b00000000;
        {4'd0, 4'd1}:  char_data = 8'b00000000;
        {4'd0, 4'd2}:  char_data = 8'b01111000;
        {4'd0, 4'd3}:  char_data = 8'b01101100;
        {4'd0, 4'd4}:  char_data = 8'b01100110;
        {4'd0, 4'd5}:  char_data = 8'b01100110;
        {4'd0, 4'd6}:  char_data = 8'b01100110;
        {4'd0, 4'd7}:  char_data = 8'b01100110;
        {4'd0, 4'd8}:  char_data = 8'b01100110;
        {4'd0, 4'd9}:  char_data = 8'b01100110;
        {4'd0, 4'd10}: char_data = 8'b01101100;
        {4'd0, 4'd11}: char_data = 8'b01111000;
        {4'd0, 4'd12}: char_data = 8'b00000000;
        {4'd0, 4'd13}: char_data = 8'b00000000;
        {4'd0, 4'd14}: char_data = 8'b00000000;
        {4'd0, 4'd15}: char_data = 8'b00000000;
        
        // 'i' - 字符1
        {4'd1, 4'd0}:  char_data = 8'b00000000;
        {4'd1, 4'd1}:  char_data = 8'b00000000;
        {4'd1, 4'd2}:  char_data = 8'b00011000;
        {4'd1, 4'd3}:  char_data = 8'b00011000;
        {4'd1, 4'd4}:  char_data = 8'b00000000;
        {4'd1, 4'd5}:  char_data = 8'b00011000;
        {4'd1, 4'd6}:  char_data = 8'b00011000;
        {4'd1, 4'd7}:  char_data = 8'b00011000;
        {4'd1, 4'd8}:  char_data = 8'b00011000;
        {4'd1, 4'd9}:  char_data = 8'b00011000;
        {4'd1, 4'd10}: char_data = 8'b00011000;
        {4'd1, 4'd11}: char_data = 8'b00011000;
        {4'd1, 4'd12}: char_data = 8'b00000000;
        {4'd1, 4'd13}: char_data = 8'b00000000;
        {4'd1, 4'd14}: char_data = 8'b00000000;
        {4'd1, 4'd15}: char_data = 8'b00000000;
        
        // 'm' - 字符2
        {4'd2, 4'd0}:  char_data = 8'b00000000;
        {4'd2, 4'd1}:  char_data = 8'b00000000;
        {4'd2, 4'd2}:  char_data = 8'b00000000;
        {4'd2, 4'd3}:  char_data = 8'b00000000;
        {4'd2, 4'd4}:  char_data = 8'b00000000;
        {4'd2, 4'd5}:  char_data = 8'b01101100;
        {4'd2, 4'd6}:  char_data = 8'b11111110;
        {4'd2, 4'd7}:  char_data = 8'b11010110;
        {4'd2, 4'd8}:  char_data = 8'b11010110;
        {4'd2, 4'd9}:  char_data = 8'b11010110;
        {4'd2, 4'd10}: char_data = 8'b11010110;
        {4'd2, 4'd11}: char_data = 8'b11000110;
        {4'd2, 4'd12}: char_data = 8'b00000000;
        {4'd2, 4'd13}: char_data = 8'b00000000;
        {4'd2, 4'd14}: char_data = 8'b00000000;
        {4'd2, 4'd15}: char_data = 8'b00000000;
        
        default: char_data = 8'b00000000;
    endcase
end

endmodule


module char_rom_comb
(
    input       [3:0]   char_index,  
    input       [3:0]   char_line,    
    output reg  [7:0]   char_data     
);

always @(*) begin
    case ({char_index, char_line})
        // 'C' - 字符0
        {4'd0, 4'd0}:  char_data = 8'b00000000;
        {4'd0, 4'd1}:  char_data = 8'b00000000;
        {4'd0, 4'd2}:  char_data = 8'b00111100;
        {4'd0, 4'd3}:  char_data = 8'b01100110;
        {4'd0, 4'd4}:  char_data = 8'b01100000;
        {4'd0, 4'd5}:  char_data = 8'b01100000;
        {4'd0, 4'd6}:  char_data = 8'b01100000;
        {4'd0, 4'd7}:  char_data = 8'b01100000;
        {4'd0, 4'd8}:  char_data = 8'b01100000;
        {4'd0, 4'd9}:  char_data = 8'b01100110;
        {4'd0, 4'd10}: char_data = 8'b00111100;
        {4'd0, 4'd11}: char_data = 8'b00000000;
        {4'd0, 4'd12}: char_data = 8'b00000000;
        {4'd0, 4'd13}: char_data = 8'b00000000;
        {4'd0, 4'd14}: char_data = 8'b00000000;
        {4'd0, 4'd15}: char_data = 8'b00000000;
        
        // 'o' - 字符1
        {4'd1, 4'd0}:  char_data = 8'b00000000;
        {4'd1, 4'd1}:  char_data = 8'b00000000;
        {4'd1, 4'd2}:  char_data = 8'b00000000;
        {4'd1, 4'd3}:  char_data = 8'b00000000;
        {4'd1, 4'd4}:  char_data = 8'b00111100;
        {4'd1, 4'd5}:  char_data = 8'b01100110;
        {4'd1, 4'd6}:  char_data = 8'b01100110;
        {4'd1, 4'd7}:  char_data = 8'b01100110;
        {4'd1, 4'd8}:  char_data = 8'b01100110;
        {4'd1, 4'd9}:  char_data = 8'b01100110;
        {4'd1, 4'd10}: char_data = 8'b00111100;
        {4'd1, 4'd11}: char_data = 8'b00000000;
        {4'd1, 4'd12}: char_data = 8'b00000000;
        {4'd1, 4'd13}: char_data = 8'b00000000;
        {4'd1, 4'd14}: char_data = 8'b00000000;
        {4'd1, 4'd15}: char_data = 8'b00000000;
        
        // 'm' - 字符2
        {4'd2, 4'd0}:  char_data = 8'b00000000;
        {4'd2, 4'd1}:  char_data = 8'b00000000;
        {4'd2, 4'd2}:  char_data = 8'b00000000;
        {4'd2, 4'd3}:  char_data = 8'b00000000;
        {4'd2, 4'd4}:  char_data = 8'b11111100;
        {4'd2, 4'd5}:  char_data = 8'b11010110;
        {4'd2, 4'd6}:  char_data = 8'b11010110;
        {4'd2, 4'd7}:  char_data = 8'b11010110;
        {4'd2, 4'd8}:  char_data = 8'b11010110;
        {4'd2, 4'd9}:  char_data = 8'b11010110;
        {4'd2, 4'd10}: char_data = 8'b11000110;
        {4'd2, 4'd11}: char_data = 8'b00000000;
        {4'd2, 4'd12}: char_data = 8'b00000000;
        {4'd2, 4'd13}: char_data = 8'b00000000;
        {4'd2, 4'd14}: char_data = 8'b00000000;
        {4'd2, 4'd15}: char_data = 8'b00000000;
        
        // 'b' - 字符3
        {4'd3, 4'd0}:  char_data = 8'b00000000;
        {4'd3, 4'd1}:  char_data = 8'b00000000;
        {4'd3, 4'd2}:  char_data = 8'b01100000;
        {4'd3, 4'd3}:  char_data = 8'b01100000;
        {4'd3, 4'd4}:  char_data = 8'b01111100;
        {4'd3, 4'd5}:  char_data = 8'b01100110;
        {4'd3, 4'd6}:  char_data = 8'b01100110;
        {4'd3, 4'd7}:  char_data = 8'b01100110;
        {4'd3, 4'd8}:  char_data = 8'b01100110;
        {4'd3, 4'd9}:  char_data = 8'b01100110;
        {4'd3, 4'd10}: char_data = 8'b01111100;
        {4'd3, 4'd11}: char_data = 8'b00000000;
        {4'd3, 4'd12}: char_data = 8'b00000000;
        {4'd3, 4'd13}: char_data = 8'b00000000;
        {4'd3, 4'd14}: char_data = 8'b00000000;
        {4'd3, 4'd15}: char_data = 8'b00000000;
        
        default: char_data = 8'b00000000;
    endcase
end

endmodule

