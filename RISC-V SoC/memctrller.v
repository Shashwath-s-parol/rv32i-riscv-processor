module memcontroller(
    input [31:0]awaddr,araddr,sramreadval,
    input [7:0]awlen,arlen,
    input [2:0]awsize,arsize,
    input [1:0]awburst,arburst,
    input [3:0]awid,arid,
    input wlast,awvalid,arvalid,wvalid,clk,rst,bready,rready,
    input [3:0]wstrb,
    input [31:0]wdata,sramread,
    output reg awready,arready,wready,wesram,resram,rlast,bvalid,rvalid, 
    output reg [1:0] bresp,rresp,
    output reg [3:0]strbsram,bid,readrespid,
    output reg [9:0] sramwadress,sramradress,
    output reg [31:0] sramwrite,interval // Val from SRAM -> Interconnect
);
    parameter s0 = 3'b000;
    parameter s1 = 3'b001;
    parameter s2 = 3'b011;     // Write FSM States
    parameter s3 = 3'b101;
    parameter s4 = 3'b110;
    parameter s5 = 3'b111;
   
    parameter p0 = 3'b000;
    parameter p1 = 3'b001;
    parameter p2 = 3'b010;     // Read FSM States
    parameter p3 = 3'b011;
    parameter p4 = 3'b100;
    parameter p5 = 3'b110;
    parameter p6 = 3'b111;

    reg weaw,wew,reaw,wear,rew,rear,lastw;
    wire [48:0]raw,rar; reg [7:0] wadresslen,radresslen,counterw,counterr; reg [1:0]burstaw,burstar;
    wire [36:0] rw;
    reg [31:0] data,wadress,radress;
    reg [3:0] wid,rid,strb;
    reg [9:0] wrap_baser,wrap_basew;
    wire fullaw,fullw,fullar,emptyaw,emptyw,emptyar,countaw,countw,countar;
    wire [48:0]awmd; // AW METADATA
    wire [36:0]wmd;  // W METADATA
    wire [48:0]armd; // R METADATA   
    reg [2:0] statew,nextstatew,stater,nextstater,sizeaw,sizear;
     
    assign awmd = {awaddr,awlen,awsize,awburst,awid};
    assign wmd = {wdata,wstrb,wlast};
    assign armd = {araddr,arlen,arsize,arburst,arid};    
            
    fifo #(49,6) aw1(clk,rst,weaw,reaw,awmd,raw,fullaw,emptyaw,countaw);
    fifo #(37,6) w1(clk,rst,wew,rew,wmd,rw,fullw,emptyw,countw);
    fifo #(49,6) ar1(clk,rst,wear,rear,armd,rar,fullar,emptyar,countar);

    always @(posedge clk or posedge rst)
    begin
        if (rst) 
            begin
                bvalid       <= 1'b0;
                bresp        <= 2'b00;
                bid          <= 4'b0000;
                wesram       <= 1'b0;
                resram       <= 1'b0;
                sramwadress  <= 10'b0;
                sramwrite    <= 32'b0;
                strbsram     <= 4'b0;
                counterw     <= 8'd0;
                nextstatew   <= s0;
                statew       <= s0;
            end
        else       
        begin   
            statew <= nextstatew;    
            case(statew)
                s0:
                     begin
                        if(!emptyaw)
                            begin
                                nextstatew <= s1;
                                reaw <= 1'b1;
                                counterw <= 8'd0;
                            end
                        else
                            nextstatew <= s0;
                     end
                s1:
                    begin
                        if(!emptyw)
                            begin
                                nextstatew <= s2;
                                rew <= 1'b1;
                                reaw <= 1'b0;
                            end
                        else
                            nextstatew <= s1;
                    end  
                s2:
                    begin
                        wadress <= raw[48:17];
                        wadresslen <= raw[16:9];
                        wid <= raw[3:0];
                        sizeaw <= raw[8:6];
                        burstaw <= raw[5:4];
                        rew <= 1'b0;
                        nextstatew <= s3;
                    end  
                s3:
                    begin
                        data <= rw[36:5];
                        strb <= rw[4:1];
                        lastw <= rw[0];
                        wrap_basew <= (wadress & ~(((wadresslen+1)*(2**sizeaw))-1));
                        nextstatew <= s4;
                    end
                s4:
                    begin
                        if(burstaw == 2'b01)     // INCR
                           begin
                            sramwadress <= ((wadress) + (2**sizeaw)*(counterw))>>2;
                           end
                       else if(burstaw == 2'b00) // FIXED
                            begin
                                sramwadress <= (wadress>>2); 
                            end
                        else // WRAP
                            begin                                                          // Total no of Bytes 👇
                                if((((sramwadress<<2) + (2**sizeaw)*counterw)) >= (wrap_basew + (wadresslen+1)*(2**sizeaw)))
                                    sramwadress <= wrap_basew>>2;
                                else
                                    sramwadress <= ((wadress) + (2**sizeaw)*(counterw))>>2;
                            end 
                        wesram <= 1'b1;
                        sramwrite <= data;
                        strbsram <= strb;
                        counterw <= counterw + 8'd1; 
                        if((counterw == wadresslen) && (lastw == 1'b1))
                            begin
                                nextstatew <= s5;
                                bid <= wid;
                            end
                        else
                            nextstatew <= s1;
                     end
                s5:
                     begin
                        wesram <= 1'b0;
                        bvalid <= 1'b1;
                        bresp <= 2'b00;
                        if(bvalid && bready)
                            begin
                                nextstatew <= s0;
                                bvalid <= 1'b0;
                            end
                        else
                            nextstatew <= s5;
                     end
            endcase
        end
   end
                                        
                                        // Read FSM
                                        
    always @(posedge clk or posedge rst)
            begin        
                if (rst)
                    begin
                        rvalid       <= 1'b0;
                        rresp        <= 2'b00;
                        rid          <= 4'b0000;
                        wesram       <= 1'b0;
                        resram       <= 1'b0;
                        sramradress  <= 10'b0;
                        sramwrite    <= 32'b0;
                        strbsram     <= 4'b0;
                        counterr     <= 8'd0;
                        nextstater   <= p0;
                        stater       <= p0;
                    end
                else
                    begin
                    stater <= nextstater;    
                    case(stater)
                        p0:
                             begin
                                if(!emptyar)
                                    begin
                                        nextstater <= p1;
                                        rear <= 1'b1;
                                        counterr <= 8'd0;
                                    end
                                else
                                    nextstater <= p0;
                             end
                        p1:
                            begin
                                radress <= rar[48:17];
                                radresslen <= rar[16:9];
                                rid <= rar[3:0];
                                sizear <= rar[8:6];
                                burstar <= rar[5:4];
                                rear <= 1'b0;
                                nextstater <= p2;
                                wrap_baser <= (radress & ~(((radresslen+1)*(2**sizear))-1));
                            end  
                        p2:
                             begin //  Right Shift by 2 bcoz interconnect is byte adressable and SRAM is word adressable 
                                if(burstar == 2'b01)   // INCR
                                    begin
                                        sramradress <= (radress + (2**sizear)*counterr)>>2; //so >>2 = divide by 4
                                    end  
                                else if(burstar == 2'b00)  // FIXED
                                    begin
                                        sramradress <= (radress>>2);
                                    end 
                                else // WRAP
                                    begin                                                          // Total no of Bytes 👇
                                        if((sramradress<<2 + (2**sizear)*counterr) >= (wrap_baser + (radresslen+1)*(2**sizear)))
                                            sramradress <= wrap_baser>>2;
                                        else
                                            sramradress <= (radress + (2**sizear)*counterr)>>2;
                                    end
                                resram <= 1'b1;
                                nextstater <= p3;
                             end
                        p3:
                            begin
                                nextstater <= p4; // Wait for SRAM to generate Read Value
                                resram <= 1'b0;
                            end
                        p4:
                             begin
                                interval <= sramreadval;
                                rvalid <= 1'b1;
                                counterr <= counterr + 8'd1;
                                if((counterr == radresslen))
                                    begin
                                        nextstater <= p6;
                                        readrespid <= rid;
                                        rresp <= 2'b00;
                                        rlast <= 1'b1;
                                    end
                                else
                                    begin
                                        nextstater <= p5;
                                        readrespid <= rid;
                                        rlast <= 1'b0;
                                    end
                             end
                         p5:
                            begin
                                if(rvalid && rready)
                                    begin
                                        nextstater <= p2;
                                        rvalid <= 1'b0;
                                    end
                                else
                                    nextstater <= p5;
                            end
                        p6:
                            begin
                                if(rvalid && rready && rlast)
                                    begin
                                        nextstater <= p0;
                                        rvalid <= 1'b0;
                                        rlast <= 1'b0;
                                    end
                                else
                                    nextstater <= p6;
                            end
                    endcase
              end
        end
    
    always @(*)
        begin
            if (fullaw)
                awready = 1'b0;
            else    
                awready = 1'b1;
                
            if (fullw)
                wready = 1'b0;
            else    
                wready = 1'b1;
            
            if (fullar)
                arready = 1'b0;
            else    
                arready = 1'b1;
                
            if (awvalid && awready)
                begin
                    weaw = 1'b1;
                end
            else
                weaw = 1'b0;
                
            if (arvalid && arready)
                begin
                    wear = 1'b1;
                end
            else
                wear = 1'b0;
                
            if (wvalid && wready)
                begin
                    wew = 1'b1;
                end 
            else
                wew = 1'b0;                
        end
endmodule

module fifo #(
    parameter width = 49,
    parameter depth = 4
)(
    input  clk,rst,we,re,
    input  [width-1:0] wrdata,
    output reg [width-1:0] rddata,
    output full,empty,
    output reg [depth-1:0] count
);

    reg [width-1:0] fifomem [0:depth-1];
    reg [depth-1:0] wrptr,rdptr;
    wire write_allowed,read_allowed;

    assign full  = (count == depth);
    assign empty = (count == 0);
    assign write_allowed = we && !full;
    assign read_allowed  = re && !empty;

    always @(posedge clk) 
        begin
            if (rst)
                 begin
                    wrptr  <= 0;
                    rdptr  <= 0;
                    count  <= 0;
                    rddata <= 0;
                end
            else 
                begin
                    if (write_allowed)
                         begin
                            fifomem[wrptr] <= wrdata;
                            if (wrptr == depth-1)
                                wrptr <= 0;
                            else
                                wrptr <= wrptr + 1'b1;
                         end
                    if (read_allowed) 
                        begin
                            rddata <= fifomem[rdptr];
                            if (rdptr == depth-1)
                                rdptr <= 0;
                            else
                                rdptr <= rdptr + 1'b1;
                        end
                    case ({write_allowed, read_allowed})
                        2'b10: count <= count + 1'b1;
                        2'b01: count <= count - 1'b1;
                        2'b11: count <= count;
                        2'b00: count <= count;
                    endcase 
                 end
            end
endmodule

module sram(
    input we,re,clk,
    input [3:0]wstrb,
    input [9:0]writeaddress,readadress,
    input [31:0]writedata,
    output reg [31:0]readdata
);
    reg [31:0] sramem [0:1023]; // 4KB SRAM 32 X 1024 bytes
    
    always @(posedge clk)
        begin
            if(we)
                begin
                    if (wstrb[0])
                        sramem[writeaddress][7:0]   <= writedata[7:0];
                    if (wstrb[1])
                        sramem[writeaddress][15:8]  <= writedata[15:8];
                    if (wstrb[2])
                        sramem[writeaddress][23:16] <= writedata[23:16];
                    if (wstrb[3])
                        sramem[writeaddress][31:24] <= writedata[31:24];
                end
            if (re)
                readdata <= sramem[readadress];
        end  
endmodule

module sramtb;
    reg we,re,clk;
    reg [31:0]writedata;
    reg [3:0] wstrb;
    reg [9:0]address;
    wire [31:0]readvalue;
    
    sram s1(we,re,clk,wstrb,address,writedata,readvalue);
    
    initial begin
    clk = 1'b0; s1.sramem[150] = 32'd389;
    #4 address = 10'd100; we = 1'b1;writedata = 32'hffffffff; wstrb = 4'b0111;
    #2 $display("Write value %b",s1.sramem[100]);
    #7 address = 10'd150; re = 1'b1; we = 1'b0;
    #7 $display("Read value %d",readvalue);

    #50 $finish;
    end
    
    always #5 clk = ~clk;

endmodule

module memctrllertb;
    reg [31:0]awaddr,araddr;
    reg [7:0]awlen,arlen;
    reg [2:0]awsize,arsize;
    reg [1:0]awburst,arburst;
    reg [3:0]awid,arid;
    reg wlast,awvalid,arvalid,wvalid,clk,rst,bready,rready;
    reg [3:0]wstrb;
    reg [31:0]wdata,sramread;
    wire awready,arready,wready,wesram,resram,rlast,bvalid,rvalid;
    wire [1:0] bresp,rresp;
    wire [3:0]strbsram,bid,readrespid;
    wire [9:0] sramadress,sramradress;
    wire [31:0] sramwrite,interval,sramreadval;

    memcontroller mc1(awaddr,araddr,sramreadval,awlen,arlen,awsize,arsize,awburst,arburst,awid,arid,
    wlast,awvalid,arvalid,wvalid,clk,rst,bready,rready,wstrb,wdata,sramread,awready,arready,wready,wesram,
    resram,rlast,bvalid,rvalid,bresp,rresp,strbsram,bid,readrespid,sramwadress,sramradress,sramwrite,interval);
    sram s1(wesram,resram,clk,strbsram,sramwadress,sramradress,sramwrite,sramreadval);   
        initial begin
            clk = 1'b0;
            rst = 1'b1;
//            s1.sramem[25] = 32'd370;
//            s1.sramem[26] = 32'd100;
//            s1.sramem[27] = 32'd182;
//            s1.sramem[28] = 32'd156;
//            s1.sramem[29] = 32'd450;
            #1 araddr = 32'd100;
            arlen  = 3;
            arsize = 2;
            arvalid = 1'b1;
            arid = 5;
            #8 rst = 1'b0; 
            #150 rready = 1'b1;
            $display("SRAM output %b time %0t",sramreadval,$time);
     #100   $display("SRAM output %b time %0t",sramreadval,$time);
     #60    $display("SRAM output %b time %0t",sramreadval,$time);
     #100   $display("SRAM output %b time %0t",sramreadval,$time);
     #400   $finish;
        end
        
always #5 clk = ~clk;
endmodule