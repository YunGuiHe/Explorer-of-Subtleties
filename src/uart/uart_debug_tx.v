
//////////////////////////////////////////////////////////////////////////////////
//Module: uart_debug_tx
//串口通信
//////////////////////////////////////////////////////////////////////////////////


`timescale 1ns/1ps

module uart_debug_tx
#(
    parameter CLOCK_FREQ = 96_000_000,  
    parameter BAUD_RATE  = 115200       
)
(
    input               clk,
    input               rst_n,
    
    // AE调试信号输入
    input               ae_update,              
    input signed [8:0]  debug_error,            
    input        [7:0]  current_brightness,     
    input        [15:0] debug_exposure_level,   
    input        [7:0]  ae_analog_gain,         
    input        [15:0] ae_exposure_time,      
    
    // UART TX接口
    output reg          uart_tx,
    output              tx_busy              
);

//----------------------------------------------------
// UART波特率发生器
//----------------------------------------------------
localparam BAUD_DIV = CLOCK_FREQ / BAUD_RATE;  // 96M/115200 = 833

reg [15:0] baud_cnt;
reg baud_tick;

always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        baud_cnt <= 16'd0;
        baud_tick <= 1'b0;
    end
    else begin
        if (baud_cnt >= (BAUD_DIV - 1)) begin
            baud_cnt <= 16'd0;
            baud_tick <= 1'b1;
        end
        else begin
            baud_cnt <= baud_cnt + 1'b1;
            baud_tick <= 1'b0;
        end
    end
end

//----------------------------------------------------
// AE更新信号边沿检测
//----------------------------------------------------
reg [1:0] ae_update_sync;
wire ae_update_pulse;

always @(posedge clk or negedge rst_n) begin
    if (!rst_n)
        ae_update_sync <= 2'b00;
    else
        ae_update_sync <= {ae_update_sync[0], ae_update};
end

assign ae_update_pulse = ae_update_sync[0] && !ae_update_sync[1];

//----------------------------------------------------
// 数据包缓存
//----------------------------------------------------
reg [7:0] tx_buffer [0:11];  // 12字节数据包
reg [3:0] tx_byte_index;     // 当前发送的字节索引
reg [3:0] tx_bit_index;      // 当前发送的bit索引
reg       tx_active;         // 发送进行中标志

// 采样调试数据并填充缓存
always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        tx_buffer[0]  <= 8'h00;
        tx_buffer[1]  <= 8'h00;
        tx_buffer[2]  <= 8'h00;
        tx_buffer[3]  <= 8'h00;
        tx_buffer[4]  <= 8'h00;
        tx_buffer[5]  <= 8'h00;
        tx_buffer[6]  <= 8'h00;
        tx_buffer[7]  <= 8'h00;
        tx_buffer[8]  <= 8'h00;
        tx_buffer[9]  <= 8'h00;
        tx_buffer[10] <= 8'h00;
        tx_buffer[11] <= 8'h00;
    end
    else if (ae_update_pulse && !tx_active) begin
        // 包头
        tx_buffer[0]  <= 8'hAA;
        tx_buffer[1]  <= 8'h55;
        
        // 误差值（9位有符号，符号扩展到16位）
        tx_buffer[2]  <= {8{debug_error[8]}};        
        tx_buffer[3]  <= debug_error[7:0];            
        
        // 当前亮度
        tx_buffer[4]  <= current_brightness;
        
        // 曝光等级
        tx_buffer[5]  <= debug_exposure_level[15:8];  
        tx_buffer[6]  <= debug_exposure_level[7:0];   
        
        // 增益值（扩展到16位）
        tx_buffer[7]  <= 8'h00;                       
        tx_buffer[8]  <= ae_analog_gain;              
        
        // 曝光时间
        tx_buffer[9]  <= ae_exposure_time[15:8];      
        tx_buffer[10] <= ae_exposure_time[7:0];       
        
        // 校验和（字节2-10的异或）
        tx_buffer[11] <= {8{debug_error[8]}} ^ debug_error[7:0] ^ 
                         current_brightness ^
                         debug_exposure_level[15:8] ^ debug_exposure_level[7:0] ^
                         8'h00 ^ ae_analog_gain ^
                         ae_exposure_time[15:8] ^ ae_exposure_time[7:0];
    end
end

//----------------------------------------------------
// UART发送状态机
//----------------------------------------------------
localparam TX_IDLE  = 2'd0;
localparam TX_START = 2'd1;
localparam TX_DATA  = 2'd2;
localparam TX_STOP  = 2'd3;

reg [1:0] tx_state;

always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        uart_tx       <= 1'b1;  // 空闲为高
        tx_state      <= TX_IDLE;
        tx_active     <= 1'b0;
        tx_byte_index <= 4'd0;
        tx_bit_index  <= 4'd0;
    end
    else begin
        case (tx_state)
            TX_IDLE: begin
                uart_tx <= 1'b1;
                
                if (ae_update_pulse) begin
                    tx_active     <= 1'b1;
                    tx_byte_index <= 4'd0;
                    tx_bit_index  <= 4'd0;
                    tx_state      <= TX_START;
                end
            end
            
            TX_START: begin
                if (baud_tick) begin
                    uart_tx  <= 1'b0;  // 起始位
                    tx_state <= TX_DATA;
                    tx_bit_index <= 4'd0;
                end
            end
            
            TX_DATA: begin
                if (baud_tick) begin
                    uart_tx <= tx_buffer[tx_byte_index][tx_bit_index];
                    
                    if (tx_bit_index >= 4'd7) begin
                        tx_state <= TX_STOP;
                    end
                    else begin
                        tx_bit_index <= tx_bit_index + 1'b1;
                    end
                end
            end
            
            TX_STOP: begin
                if (baud_tick) begin
                    uart_tx <= 1'b1;  // 停止位
                    
                    if (tx_byte_index >= 4'd11) begin
                        // 所有字节发送完成
                        tx_active     <= 1'b0;
                        tx_byte_index <= 4'd0;
                        tx_state      <= TX_IDLE;
                    end
                    else begin
                        // 发送下一个字节
                        tx_byte_index <= tx_byte_index + 1'b1;
                        tx_state      <= TX_START;
                    end
                end
            end
            
            default: begin
                tx_state <= TX_IDLE;
            end
        endcase
    end
end

//----------------------------------------------------
// 输出busy信号
//----------------------------------------------------
assign tx_busy = tx_active;

endmodule

