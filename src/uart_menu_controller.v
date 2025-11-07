/*-----------------------------------------------------------------------
Module: uart_menu_controller
串口通信控制
-----------------------------------------------------------------------*/

`timescale 1ns/1ps

module uart_menu_controller
#(
    parameter CLOCK_FREQ = 96000000,  
    parameter BAUD_RATE = 115200      
)
(
    
    input               clk,
    input               rst_n,
    
    
    input               key_flag,      
    input       [1:0]   key_value,     
    
  
    input               fpga_rxd,      
    output              fpga_txd,      
    
    
    output reg  [7:0]   display_mode,
    
 
    output reg          ae_enable,     
    

    output reg          grid_enable,   
    output reg          grid_size,     
    output reg          cross_enable,  
    output reg  [1:0]   overlay_color, 
    output reg          osd_text_enable,  
    
  
    output reg          sharpen_enable,   
    output reg  [3:0]   sharpen_level,    
    
 
    output reg          gamma_enable,     
    output reg  [3:0]   gamma_value     
);


localparam DEVIDE_CNT = CLOCK_FREQ / (BAUD_RATE * 16);  // 96MHz / (115200 * 16) = 52

wire divide_clken;
integer_divider	
#(
    .DEVIDE_CNT(DEVIDE_CNT)
)
u_integer_divider
(
    .clk            (clk),
    .rst_n          (rst_n),
    .divide_clken   (divide_clken)
);

wire clken_16bps = divide_clken;


wire        rxd_flag;
wire [7:0]  rxd_data;

uart_receiver u_uart_receiver
(
    .clk            (clk),
    .rst_n          (rst_n),
    .clken_16bps    (clken_16bps),
    .rxd            (fpga_rxd),
    .rxd_data       (rxd_data),
    .rxd_flag       (rxd_flag)
);


reg         txd_en;
reg [7:0]   txd_data;
wire        txd_flag;

uart_transfer u_uart_transfer
(
    .clk            (clk),
    .rst_n          (rst_n),
    .clken_16bps    (clken_16bps),
    .txd            (fpga_txd),
    .txd_en         (txd_en),
    .txd_data       (txd_data),
    .txd_flag       (txd_flag)
);


reg [7:0] main_menu [0:269];

initial begin
    // "\r\n==== Menu ====\r\n"
    main_menu[0]   = 8'h0D; main_menu[1]   = 8'h0A; // \r\n
    main_menu[2]   = "="; main_menu[3]   = "="; main_menu[4]   = "="; main_menu[5]   = "="; main_menu[6]   = " ";
    main_menu[7]   = "M"; main_menu[8]   = "e"; main_menu[9]   = "n"; main_menu[10]  = "u"; main_menu[11]  = " ";
    main_menu[12]  = "="; main_menu[13]  = "="; main_menu[14]  = "="; main_menu[15]  = "=";
    main_menu[16]  = 8'h0D; main_menu[17]  = 8'h0A; // \r\n
    main_menu[18]  = 8'h00; main_menu[19]  = 8'h00; main_menu[20]  = 8'h00; main_menu[21]  = 8'h00;
    main_menu[22]  = 8'h00; main_menu[23]  = 8'h00; main_menu[24]  = 8'h00; main_menu[25]  = 8'h00;
    main_menu[26]  = 8'h00; main_menu[27]  = 8'h00; main_menu[28]  = 8'h00; main_menu[29]  = 8'h00;
    main_menu[30]  = 8'h00; main_menu[31]  = 8'h00; main_menu[32]  = 8'h00; main_menu[33]  = 8'h00;
    main_menu[34]  = 8'h00; main_menu[35]  = 8'h00; main_menu[36]  = 8'h00; main_menu[37]  = 8'h00;
    main_menu[38]  = 8'h00; main_menu[39]  = 8'h00; main_menu[40]  = 8'h00; main_menu[41]  = 8'h00;
    main_menu[42]  = 8'h00; main_menu[43]  = 8'h00; main_menu[44]  = 8'h00;
    
    // "0 - AE\r\n"
    main_menu[45]  = "0"; main_menu[46]  = " "; main_menu[47]  = "-"; main_menu[48]  = " ";
    main_menu[49]  = "A"; main_menu[50]  = "E";
    main_menu[51]  = 8'h0D; main_menu[52]  = 8'h0A; // \r\n
    main_menu[53]  = 8'h00; main_menu[54]  = 8'h00; main_menu[55]  = 8'h00; main_menu[56]  = 8'h00; main_menu[57]  = 8'h00;
    main_menu[58]  = 8'h00; main_menu[59]  = 8'h00;
    main_menu[60]  = 8'h00; main_menu[61]  = 8'h00; main_menu[62]  = 8'h00;
    main_menu[63]  = 8'h00; main_menu[64]  = 8'h00;
    
    // "1 - Original\r\n"
    main_menu[65]  = "1"; main_menu[66]  = " "; main_menu[67]  = "-"; main_menu[68]  = " ";
    main_menu[69]  = "O"; main_menu[70]  = "r"; main_menu[71]  = "i"; main_menu[72]  = "g";
    main_menu[73]  = "i"; main_menu[74]  = "n"; main_menu[75]  = "a"; main_menu[76]  = "l";
    main_menu[77]  = 8'h0D; main_menu[78]  = 8'h0A; // \r\n
    main_menu[79]  = 8'h00; main_menu[80]  = 8'h00; main_menu[81]  = 8'h00;
    main_menu[82]  = 8'h00; main_menu[83]  = 8'h00; main_menu[84]  = 8'h00; main_menu[85]  = 8'h00; main_menu[86]  = 8'h00; main_menu[87]  = 8'h00;
    main_menu[88]  = 8'h00; main_menu[89]  = 8'h00; main_menu[90]  = 8'h00; main_menu[91]  = 8'h00; main_menu[92]  = 8'h00; main_menu[93]  = 8'h00;
    main_menu[94]  = 8'h00; main_menu[95]  = 8'h00;
    
    // "2 - MWB\r\n"
    main_menu[96]  = "2"; main_menu[97]  = " "; main_menu[98]  = "-"; main_menu[99]  = " ";
    main_menu[100] = "M"; main_menu[101] = "W"; main_menu[102] = "B";
    main_menu[103] = 8'h0D; main_menu[104] = 8'h0A; // \r\n
    main_menu[105] = 8'h00; main_menu[106] = 8'h00; main_menu[107] = 8'h00; main_menu[108] = 8'h00; main_menu[109] = 8'h00;
    main_menu[110] = 8'h00; main_menu[111] = 8'h00; main_menu[112] = 8'h00; main_menu[113] = 8'h00; main_menu[114] = 8'h00; main_menu[115] = 8'h00;
    main_menu[116] = 8'h00; main_menu[117] = 8'h00; main_menu[118] = 8'h00; main_menu[119] = 8'h00; main_menu[120] = 8'h00;
    main_menu[121] = 8'h00; main_menu[122] = 8'h00; main_menu[123] = 8'h00;
    main_menu[124] = 8'h00; main_menu[125] = 8'h00;
    
    // "3 - AWB\r\n"
    main_menu[126] = "3"; main_menu[127] = " "; main_menu[128] = "-"; main_menu[129] = " ";
    main_menu[130] = "A"; main_menu[131] = "W"; main_menu[132] = "B";
    main_menu[133] = 8'h0D; main_menu[134] = 8'h0A; // \r\n
    main_menu[135] = 8'h00; main_menu[136] = 8'h00; main_menu[137] = 8'h00; main_menu[138] = 8'h00; main_menu[139] = 8'h00;
    main_menu[140] = 8'h00; main_menu[141] = 8'h00; main_menu[142] = 8'h00; main_menu[143] = 8'h00; main_menu[144] = 8'h00; main_menu[145] = 8'h00;
    main_menu[146] = 8'h00; main_menu[147] = 8'h00; main_menu[148] = 8'h00; main_menu[149] = 8'h00; main_menu[150] = 8'h00; main_menu[151] = 8'h00;
    main_menu[152] = 8'h00; main_menu[153] = 8'h00;
    
    // "4 - Dim\r\n"
    main_menu[154] = "4"; main_menu[155] = " "; main_menu[156] = "-"; main_menu[157] = " ";
    main_menu[158] = "D"; main_menu[159] = "i"; main_menu[160] = "m";
    main_menu[161] = 8'h0D; main_menu[162] = 8'h0A; // \r\n
    main_menu[163] = 8'h00; main_menu[164] = 8'h00; main_menu[165] = 8'h00; main_menu[166] = 8'h00; main_menu[167] = 8'h00;
    main_menu[168] = 8'h00; main_menu[169] = 8'h00;
    main_menu[170] = 8'h00; main_menu[171] = 8'h00; main_menu[172] = 8'h00; main_menu[173] = 8'h00;
    main_menu[174] = 8'h00; main_menu[175] = 8'h00; main_menu[176] = 8'h00; main_menu[177] = 8'h00; main_menu[178] = 8'h00; main_menu[179] = 8'h00;
    main_menu[180] = 8'h00; main_menu[181] = 8'h00;
    
    // "5 - Denoise\r\n"
    main_menu[182] = "5"; main_menu[183] = " "; main_menu[184] = "-"; main_menu[185] = " ";
    main_menu[186] = "D"; main_menu[187] = "e"; main_menu[188] = "n"; main_menu[189] = "o"; main_menu[190] = "i";
    main_menu[191] = "s"; main_menu[192] = "e";
    main_menu[193] = 8'h0D; main_menu[194] = 8'h0A; // \r\n
    main_menu[195] = 8'h00; main_menu[196] = 8'h00; main_menu[197] = 8'h00; main_menu[198] = 8'h00; main_menu[199] = 8'h00;
    main_menu[200] = 8'h00; main_menu[201] = 8'h00;
    main_menu[202] = 8'h00; main_menu[203] = 8'h00;
    
    // "6 - Combine\r\n"
    main_menu[204] = "6"; main_menu[205] = " "; main_menu[206] = "-"; main_menu[207] = " ";
    main_menu[208] = "C"; main_menu[209] = "o"; main_menu[210] = "m"; main_menu[211] = "b"; main_menu[212] = "i";
    main_menu[213] = "n"; main_menu[214] = "e";
    main_menu[215] = 8'h0D; main_menu[216] = 8'h0A; // \r\n
    main_menu[217] = 8'h00; main_menu[218] = 8'h00; main_menu[219] = 8'h00; main_menu[220] = 8'h00; main_menu[221] = 8'h00;
    main_menu[222] = 8'h00; main_menu[223] = 8'h00;
    
    // "7 - Split Screen\r\n"
    main_menu[224] = "7"; main_menu[225] = " "; main_menu[226] = "-"; main_menu[227] = " ";
    main_menu[228] = "S"; main_menu[229] = "p"; main_menu[230] = "l"; main_menu[231] = "i"; main_menu[232] = "t"; main_menu[233] = " ";
    main_menu[234] = "S"; main_menu[235] = "c"; main_menu[236] = "r"; main_menu[237] = "e";
    main_menu[238] = "e"; main_menu[239] = "n";
    main_menu[240] = 8'h0D; main_menu[241] = 8'h0A; // \r\n
    
    // "Enter mode (0-7): "
    main_menu[242] = "E"; main_menu[243] = "n"; main_menu[244] = "t"; main_menu[245] = "e"; main_menu[246] = "r"; main_menu[247] = " ";
    main_menu[248] = "m"; main_menu[249] = "o"; main_menu[250] = "d"; main_menu[251] = "e"; main_menu[252] = " ";
    main_menu[253] = "("; main_menu[254] = "0"; main_menu[255] = "-"; main_menu[256] = "7"; main_menu[257] = ")"; 
    main_menu[258] = ":"; main_menu[259] = " ";
    main_menu[260] = 8'h00; // End marker
    main_menu[261] = 8'h00; main_menu[262] = 8'h00; main_menu[263] = 8'h00; main_menu[264] = 8'h00;
    main_menu[265] = 8'h00; main_menu[266] = 8'h00; main_menu[267] = 8'h00; main_menu[268] = 8'h00;
    main_menu[269] = 8'h00;
end


reg [7:0] left_menu [0:32];
initial begin
    left_menu[0]  = 8'h0D; left_menu[1]  = 8'h0A; // \r\n
    left_menu[2]  = "S"; left_menu[3]  = "e"; left_menu[4]  = "l"; left_menu[5]  = "e";
    left_menu[6]  = "c"; left_menu[7]  = "t"; left_menu[8]  = " ";
    left_menu[9]  = "L"; left_menu[10] = "E"; left_menu[11] = "F"; left_menu[12] = "T"; left_menu[13] = " ";
    left_menu[14] = "s"; left_menu[15] = "c"; left_menu[16] = "r"; left_menu[17] = "e"; left_menu[18] = "e"; left_menu[19] = "n"; left_menu[20] = " ";
    left_menu[21] = "("; left_menu[22] = "1"; left_menu[23] = "-"; left_menu[24] = "6"; left_menu[25] = ")"; left_menu[26] = ":"; left_menu[27] = " ";
    left_menu[28] = 8'h00; // End marker
end


reg [7:0] right_menu [0:32];
initial begin
    right_menu[0]  = "S"; right_menu[1]  = "e"; right_menu[2]  = "l"; right_menu[3]  = "e";
    right_menu[4]  = "c"; right_menu[5]  = "t"; right_menu[6]  = " ";
    right_menu[7]  = "R"; right_menu[8]  = "I"; right_menu[9]  = "G"; right_menu[10] = "H"; right_menu[11] = "T"; right_menu[12] = " ";
    right_menu[13] = "s"; right_menu[14] = "c"; right_menu[15] = "r"; right_menu[16] = "e"; right_menu[17] = "e"; right_menu[18] = "n"; right_menu[19] = " ";
    right_menu[20] = "("; right_menu[21] = "1"; right_menu[22] = "-"; right_menu[23] = "6"; right_menu[24] = ")"; right_menu[25] = ":"; right_menu[26] = " ";
    right_menu[27] = 8'h00; // End marker
end


localparam IDLE        = 4'd0;
localparam SEND_MAIN   = 4'd1;
localparam WAIT_TX1    = 4'd2;
localparam WAIT_MODE   = 4'd3;
localparam SEND_LEFT   = 4'd4;
localparam WAIT_TX2    = 4'd5;
localparam WAIT_LEFT   = 4'd6;
localparam SEND_RIGHT  = 4'd7;
localparam WAIT_TX3    = 4'd8;
localparam WAIT_RIGHT  = 4'd9;
localparam MENU_DONE   = 4'd10;

reg [3:0]  menu_state;
reg [8:0]  menu_index;
reg        key_flag_d;
reg        startup_menu_sent;
reg [23:0] startup_delay;
reg [2:0]  left_mode, right_mode;

always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        menu_state <= IDLE;
        menu_index <= 9'd0;
        txd_en <= 1'b0;
        txd_data <= 8'd0;
        key_flag_d <= 1'b0;
        startup_menu_sent <= 1'b0;
        startup_delay <= 24'd0;
        left_mode <= 3'd0;
        right_mode <= 3'd0;
        display_mode <= 8'd1;  
        ae_enable <= 1'b1;     
        grid_enable <= 1'b0;   
        grid_size <= 1'b0;     
        cross_enable <= 1'b0;  
        overlay_color <= 2'd1; 
        osd_text_enable <= 1'b1; 
        sharpen_enable <= 1'b0;  
        sharpen_level <= 4'd8;   
        gamma_enable <= 1'b0;    
        gamma_value <= 4'd6;     
    end else begin
        key_flag_d <= key_flag;
        
        
        if (startup_delay < 24'd9600000) begin
            startup_delay <= startup_delay + 24'd1;
        end
        
        case (menu_state)
            IDLE: begin
                menu_index <= 9'd0;
                txd_en <= 1'b0;
                
                if ((startup_delay == 24'd9600000 && !startup_menu_sent) ||
                    (key_flag && !key_flag_d && key_value[0])) begin
                    menu_state <= SEND_MAIN;
                end
            end
            
            SEND_MAIN: begin
                if (menu_index < 270) begin
                    txd_data <= main_menu[menu_index];
                    txd_en <= 1'b1;
                    menu_state <= WAIT_TX1;
                end else begin
                    menu_state <= WAIT_MODE;
                end
            end
            
            WAIT_TX1: begin
                txd_en <= 1'b0;
                if (txd_flag) begin
                    menu_index <= menu_index + 9'd1;
                    menu_state <= SEND_MAIN;
                end
            end
            
            WAIT_MODE: begin
                txd_en <= 1'b0;
                
                if (rxd_flag) begin
                    if (rxd_data == "7") begin
                        //
                        menu_index <= 9'd0;
                        menu_state <= SEND_LEFT;
                    end else if (rxd_data == "0") begin
                        
                        ae_enable <= ~ae_enable;  //
                        menu_state <= MENU_DONE;
                    end else if (rxd_data >= "1" && rxd_data <= "6") begin
                       
                        case (rxd_data)
                            "1": display_mode <= 8'b0_000_000_001;  
                            "2": display_mode <= 8'b0_000_000_010;  
                            "3": display_mode <= 8'b0_000_000_011;  
                            "4": display_mode <= 8'b0_000_000_100;  
                            "5": display_mode <= 8'b0_000_000_101;  
                            "6": display_mode <= 8'b0_000_000_110; 
                        endcase
                        menu_state <= MENU_DONE;
                    end else if (rxd_data == "G" || rxd_data == "g") begin
                        
                        grid_enable <= ~grid_enable;
                        menu_state <= MENU_DONE;
                    end else if (rxd_data == "S" || rxd_data == "s") begin
                        
                        grid_size <= ~grid_size;
                        menu_state <= MENU_DONE;
                    end else if (rxd_data == "X" || rxd_data == "x") begin
                        
                        cross_enable <= ~cross_enable;
                        menu_state <= MENU_DONE;
                    end else if (rxd_data == "C" || rxd_data == "c") begin
                       
                        if (overlay_color == 2'd2)
                            overlay_color <= 2'd0;  
                        else
                            overlay_color <= overlay_color + 2'd1;  
                        menu_state <= MENU_DONE;
                    end else if (rxd_data == "O" || rxd_data == "o") begin
                        
                        osd_text_enable <= ~osd_text_enable;
                        menu_state <= MENU_DONE;
                    end else if (rxd_data == "H" || rxd_data == "h") begin
                       
                        sharpen_enable <= ~sharpen_enable;
                        menu_state <= MENU_DONE;
                    end else if (rxd_data == "+" || rxd_data == "=") begin
                        
                        if (sharpen_level < 4'd15)
                            sharpen_level <= sharpen_level + 4'd1;
                        menu_state <= MENU_DONE;
                    end else if (rxd_data == "-" || rxd_data == "_") begin
                        
                        if (sharpen_level > 4'd0)
                            sharpen_level <= sharpen_level - 4'd1;
                        menu_state <= MENU_DONE;
                    end else if (rxd_data == "E" || rxd_data == "e") begin
                        
                        gamma_enable <= ~gamma_enable;
                        menu_state <= MENU_DONE;
                    end else if (rxd_data == "[" || rxd_data == "{") begin
                       
                        if (gamma_value > 4'd0)
                            gamma_value <= gamma_value - 4'd1;
                        menu_state <= MENU_DONE;
                    end else if (rxd_data == "]" || rxd_data == "}") begin
                       
                        if (gamma_value < 4'd15)
                            gamma_value <= gamma_value + 4'd1;
                        menu_state <= MENU_DONE;
                    end else begin
                       
                        menu_index <= 9'd0;
                        menu_state <= SEND_MAIN;
                    end
                end
            end
            
            SEND_LEFT: begin
                if (menu_index < 28 && left_menu[menu_index] != 8'h00) begin
                    txd_data <= left_menu[menu_index];
                    txd_en <= 1'b1;
                    menu_state <= WAIT_TX2;
                end else begin
                    menu_state <= WAIT_LEFT;
                end
            end
            
            WAIT_TX2: begin
                txd_en <= 1'b0;
                if (txd_flag) begin
                    menu_index <= menu_index + 9'd1;
                    menu_state <= SEND_LEFT;
                end
            end
            
            WAIT_LEFT: begin
                txd_en <= 1'b0;
              
                if (rxd_flag && rxd_data >= "1" && rxd_data <= "6") begin
                    left_mode <= rxd_data - "0";  
                    menu_index <= 9'd0;
                    menu_state <= SEND_RIGHT;
                end
            end
            
            SEND_RIGHT: begin
                if (menu_index < 27 && right_menu[menu_index] != 8'h00) begin
                    txd_data <= right_menu[menu_index];
                    txd_en <= 1'b1;
                    menu_state <= WAIT_TX3;
                end else begin
                    menu_state <= WAIT_RIGHT;
                end
            end
            
            WAIT_TX3: begin
                txd_en <= 1'b0;
                if (txd_flag) begin
                    menu_index <= menu_index + 9'd1;
                    menu_state <= SEND_RIGHT;
                end
            end
            
            WAIT_RIGHT: begin
                txd_en <= 1'b0;
             
                if (rxd_flag && rxd_data >= "1" && rxd_data <= "6") begin
                    right_mode <= rxd_data - "0";  
                    menu_state <= MENU_DONE;
                end
            end
            
            MENU_DONE: begin
                menu_index <= 9'd0;
                startup_menu_sent <= 1'b1;
               
                if (left_mode != 3'd0 && right_mode != 3'd0) begin
                    if (left_mode == right_mode) begin
                        
                        display_mode <= {5'b0_0000, left_mode};
                    end else begin
                        
                        display_mode <= {1'b1, left_mode, right_mode, 1'b0};
                    end
                   
                    left_mode <= 3'd0;
                    right_mode <= 3'd0;
                end
              
                menu_state <= WAIT_MODE;
            end
            
            default: menu_state <= IDLE;
        endcase
    end
end

endmodule
