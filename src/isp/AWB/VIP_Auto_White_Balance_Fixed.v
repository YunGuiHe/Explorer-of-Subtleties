/*-----------------------------------------------------------------------
Module: VIP_Auto_White_Balance_Fixed
自动白平衡模块
-----------------------------------------------------------------------*/

`timescale 1ns/1ps

module VIP_Auto_White_Balance_Fixed
#(
    parameter   [13:0]  IMG_HDISP = 1280,   // 图像宽度
    parameter   [13:0]  IMG_VDISP = 720,    // 图像高度
    parameter   [7:0]   ALPHA = 8'd64       // 平滑系数
)
(
    // 全局时钟和复位
    input               clk,                // 像素时钟
    input               rst_n,              // 低电平复位
    
    // 控制信号
    input               awb_enable,         // AWB使能 (1=使能, 0=旁路)
    
    // 输入RGB数据
    input               in_vsync,           // 帧有效信号
    input               in_href,            // 行有效信号
    input       [7:0]   in_r,               // 红色通道输入
    input       [7:0]   in_g,               // 绿色通道输入
    input       [7:0]   in_b,               // 蓝色通道输入
    
    // 输出AWB处理后的RGB数据
    output reg          out_vsync,          // 帧有效信号（延迟）
    output reg          out_href,           // 行有效信号（延迟）
    output reg  [7:0]   out_r,              // 红色通道输出
    output reg  [7:0]   out_g,              // 绿色通道输出
    output reg  [7:0]   out_b,              // 蓝色通道输出
    
    // 调试输出
    output      [15:0]  gain_r_debug,       // 当前R增益（调试用）
    output      [15:0]  gain_b_debug        // 当前B增益（调试用）
);

// 内部信号和寄存器

// 帧统计
reg [31:0]  acc_r;              // R通道累加器
reg [31:0]  acc_g;              // G通道累加器
reg [31:0]  acc_b;              // B通道累加器

// 帧统计
reg [15:0]  avg_r;              // R平均值（移位后）
reg [15:0]  avg_g;              // G平均值（移位后）
reg [15:0]  avg_b;              // B平均值（移位后）

// AWB增益
reg [15:0]  gain_r;             // R通道增益
reg [15:0]  gain_b;             // B通道增益

// 帧同步
reg [1:0]   vsync_d;            // vsync延迟寄存器用于边沿检测
wire        vsync_rising;       // vsync上升沿
wire        vsync_falling;      // vsync下降沿

// 数据对齐的流水线延迟
reg [7:0]   in_r_d1, in_r_d2;
reg [7:0]   in_g_d1, in_g_d2;
reg [7:0]   in_b_d1, in_b_d2;
reg         in_href_d1, in_href_d2;
reg         in_vsync_d1, in_vsync_d2;

// Vsync边沿检测
always @(posedge clk or negedge rst_n) begin
    if (!rst_n)
        vsync_d <= 2'b00;
    else
        vsync_d <= {vsync_d[0], in_vsync};
end

assign vsync_rising  = (vsync_d == 2'b01);  // 帧开始
assign vsync_falling = (vsync_d == 2'b10);  // 帧结束

// 阶段1: 统计收集
always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        acc_r <= 32'd0;
        acc_g <= 32'd0;
        acc_b <= 32'd0;
    end
    else if (vsync_rising) begin
        // 帧开始时重置累加器
        acc_r <= 32'd0;
        acc_g <= 32'd0;
        acc_b <= 32'd0;
    end
    else if (in_vsync && in_href && awb_enable) begin
        // 在有效像素期间累加
        acc_r <= acc_r + in_r;
        acc_g <= acc_g + in_g;
        acc_b <= acc_b + in_b;
    end
end

// 阶段2: 使用定点除法计算平均值
wire [63:0] mul_r_temp, mul_g_temp, mul_b_temp;  

// 计算乘法结果
assign mul_r_temp = acc_r * 64'd19088743;  
assign mul_g_temp = acc_g * 64'd19088743;
assign mul_b_temp = acc_b * 64'd19088743;

always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        avg_r <= 16'd128;
        avg_g <= 16'd128;
        avg_b <= 16'd128;
    end
    else if (vsync_falling && awb_enable) begin
        avg_r <= mul_r_temp[59:44];  
        avg_g <= mul_g_temp[59:44];  
        avg_b <= mul_b_temp[59:44];  
    end
end

// 阶段3: 计算灰度世界增益
reg [15:0]  avg_total;        // 总平均值 K
reg [15:0]  calc_gain_r;      // 计算的R增益
reg [15:0]  calc_gain_g;      // 计算的G增益  
reg [15:0]  calc_gain_b;      // 计算的B增益

// 计算总平均值
wire [17:0] sum_rgb = avg_r + avg_g + avg_b;  // 18位累加器
wire [15:0] avg_total_calc;
wire [33:0] mul_temp = sum_rgb * 16'd21845;
assign avg_total_calc = mul_temp[31:16];  

always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        avg_total <= 16'd128;
    end
    else if (vsync_falling && awb_enable) begin
        avg_total <= avg_total_calc;
    end
end

wire [15:0] reciprocal_r, reciprocal_g, reciprocal_b;

Reciprocal_LUT u_lut_r (
    .value(avg_r[7:0]),
    .reciprocal(reciprocal_r)
);

Reciprocal_LUT u_lut_g (
    .value(avg_g[7:0]),
    .reciprocal(reciprocal_g)
);

Reciprocal_LUT u_lut_b (
    .value(avg_b[7:0]),
    .reciprocal(reciprocal_b)
);

wire [31:0] gain_r_temp, gain_g_temp, gain_b_temp;

assign gain_r_temp = avg_total * reciprocal_r;
assign gain_g_temp = avg_total * reciprocal_g;
assign gain_b_temp = avg_total * reciprocal_b;

always @(*) begin
    
    if (avg_r == 0) begin
        calc_gain_r = 16'd256;  
    end else begin
        calc_gain_r = gain_r_temp[23:8];  
        if (calc_gain_r > 16'd512)
            calc_gain_r = 16'd512;
        else if (calc_gain_r < 16'd128)
            calc_gain_r = 16'd128;
    end
    
    // G通道增益
    if (avg_g == 0) begin
        calc_gain_g = 16'd256;
    end else begin
        calc_gain_g = gain_g_temp[23:8]; 
        if (calc_gain_g > 16'd512)
            calc_gain_g = 16'd512;
        else if (calc_gain_g < 16'd128)
            calc_gain_g = 16'd128;
    end
    
    // B通道增益
    if (avg_b == 0) begin
        calc_gain_b = 16'd256;
    end else begin
        calc_gain_b = gain_b_temp[23:8];  
        if (calc_gain_b > 16'd512)
            calc_gain_b = 16'd512;
        else if (calc_gain_b < 16'd128)
            calc_gain_b = 16'd128;
    end
end

// 阶段4: 平滑增益过渡

reg [15:0] gain_g;  

always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        gain_r <= 16'd256;  // 默认1.0倍
        gain_g <= 16'd256;  // 默认1.0倍
        gain_b <= 16'd256;  // 默认1.0倍
    end
    else if (vsync_falling && awb_enable) begin
        gain_r <= ((gain_r + calc_gain_r + calc_gain_r + calc_gain_r) >> 2);
        gain_g <= ((gain_g + calc_gain_g + calc_gain_g + calc_gain_g) >> 2);
        gain_b <= ((gain_b + calc_gain_b + calc_gain_b + calc_gain_b) >> 2);
    end
    else if (!awb_enable) begin
        gain_r <= 16'd256;
        gain_g <= 16'd256;
        gain_b <= 16'd256;
    end
end

// 阶段5: 对输入数据应用增益

always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        in_r_d1 <= 8'd0;
        in_g_d1 <= 8'd0;
        in_b_d1 <= 8'd0;
        in_href_d1 <= 1'b0;
        in_vsync_d1 <= 1'b0;
    end
    else begin
        in_r_d1 <= in_r;
        in_g_d1 <= in_g;
        in_b_d1 <= in_b;
        in_href_d1 <= in_href;
        in_vsync_d1 <= in_vsync;
    end
end

reg [23:0]  r_mult;
reg [23:0]  g_mult;  
reg [23:0]  b_mult;

always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        r_mult <= 24'd0;
        g_mult <= 24'd0;
        b_mult <= 24'd0;
        in_href_d2 <= 1'b0;
        in_vsync_d2 <= 1'b0;
    end
    else begin
        if (awb_enable) begin
            r_mult <= in_r_d1 * gain_r; 
            g_mult <= in_g_d1 * gain_g;  
            b_mult <= in_b_d1 * gain_b;
        end
        else begin    
            r_mult <= {in_r_d1, 8'd0};  
            g_mult <= {in_g_d1, 8'd0};  
            b_mult <= {in_b_d1, 8'd0};  
        end
        in_href_d2 <= in_href_d1;
        in_vsync_d2 <= in_vsync_d1;
    end
end

wire [31:0] r_temp = r_mult[23:8] * 16'd370;  
wire [31:0] b_temp = b_mult[23:8] * 16'd350;  
wire [31:0] g_temp = g_mult[23:8] * 16'd340;  

wire [15:0] r_scaled = r_temp[23:8];  
wire [15:0] g_scaled = g_temp[23:8];  
wire [15:0] b_scaled = b_temp[23:8];  

always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        out_r <= 8'd0;
        out_g <= 8'd0;
        out_b <= 8'd0;
        out_href <= 1'b0;
        out_vsync <= 1'b0;
    end
    else begin
        // 饱和到8位范围
        out_r <= (r_scaled > 16'd255) ? 8'd255 : r_scaled[7:0];
        out_g <= (g_scaled > 16'd255) ? 8'd255 : g_scaled[7:0];  
        out_b <= (b_scaled > 16'd255) ? 8'd255 : b_scaled[7:0];
        out_href <= in_href_d2;
        out_vsync <= in_vsync_d2;
    end
end

// 调试输出
assign gain_r_debug = gain_r;
assign gain_b_debug = gain_b;

endmodule

