
//=============================================================================
// 字符ROM：存储 "Denoise" (7个字符)
//=============================================================================
module char_rom_denoise
(
    input       [3:0]   char_index,   // 字符索引 (0-6)
    input       [3:0]   char_line,    // 字符行号 (0-15)
    output reg  [7:0]   char_data     // 该行的8个点阵数据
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

