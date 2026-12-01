module dma(
    input clk,rst,strtop, // Start operation from CPU to DMA
    input [7:0] length, // Length specifies No of Bytes to be transferred. NOTE: 8 bits not 32 bits 
    input [31:0] src_addr,dest_addr,
    output reg doneop_r,doneop_w, // Done operation from DMA to CPU
   
    output reg [31:0] AWADDR,
    output reg [7:0] AWLEN,                   
    output reg [2:0] AWSIZE,                // WRITE ADRESS CHANNEL 
    output reg [1:0] AWBURST,
    output reg [3:0] AWID,
    output reg AWVALID,
    input AWREADY,
      
    output reg [31:0] WDATA,
    output reg [3:0] WSTRB,                  // WRITE DATA CHANNEL
    output reg WLAST, WVALID,
    input WREADY,
    
    input [1:0]BRESP,
    input [3:0]BID,                     // WRITE RESPONSE
    input BVALID,
    output reg BREADY,                     
     
    output reg [31:0] ARADDR,
    output reg [7:0] ARLEN,
    output reg [2:0] ARSIZE,
    output reg [1:0] ARBURST,               // READ ADRESS CHANNEL
    output reg [3:0] ARID,
    output reg ARVALID,
    input ARREADY,
    
    output reg RREADY,
    input [31:0] RDATA,
    input [1:0]RRESP,
    input [3:0]RID,                         // READ DATA CHANNEL
    input RLAST,RVALID    
    );
    
    parameter s0 = 3'b000;
    parameter s1 = 3'b001;
    parameter s2 = 3'b010;
    parameter s3 = 3'b011;
    parameter s4 = 3'b100;
    
    parameter p0 = 3'b000;
    parameter p1 = 3'b001;
    parameter p2 = 3'b010;
    parameter p3 = 3'b011;
    parameter p4 = 3'b100;
    parameter p5 = 3'b101;
    parameter p6 = 3'b110;
    parameter p7 = 3'b111;
    

    wire we; reg re; 
    reg [2:0] state_r,nextstate_r,state_w,nextstate_w;
    reg [7:0] curtrdlength,curtwrlength; // Current length for read and write FSMs.
    reg [31:0] wdata,rdata,count,curtrdaddr,curtwraddr; // current adress to be used as base address when sending multiple bursts
    reg full,empty;

    // Value from source adress stored temporarily in FIFO to be written to destination adress
    fifo #(32,16) readmem(clk,rst,we,re,wdata,rdata,full,empty,count);

    always @(*)
      begin
        case(state_r)
                s0:begin
                        if(strtop && doneop_w)
                            begin
                                nextstate_r = s1;
                                curtrdaddr = src_addr; 
                                curtrdlength = length;
                                doneop_r = 1'b0;
                            end
                         else 
                            nextstate_r = s0;
                   end
                s1: begin
                        ARADDR = src_addr;
                        ARSIZE = 2;                // 4 Bits per transfer
                        ARBURST = 2'b01;           // INCR Type Burst            
                        nextstate_r = s2;
                   end
               s2: begin
                        if (length <= 64)
                            begin
                                ARLEN = (length/4) - 1;
                                ARVALID = 1'b1;
                                if (ARVALID && ARREADY)  // Since ARVALID is asserted in the same state_r, the "if" condition will definitely 
                                    begin                // be false the first time because of ARVALID everytime. Same for "else" case.
                                        nextstate_r = s4;  // Optimal Method is to assert ARVALID in this state_r and then create new state to 
                                        ARVALID = 1'b0;    // check for handshake in next state_r.
                                    end
                                else 
                                    begin
                                        nextstate_r = s2;
                                    end        
                            end
                        else
                            begin
                                ARLEN = 8'd15;  // Since our FIFO is capable of holding 16 DATAs, we pass max of 16 beats. 
                                ARVALID = 1'b1;
                                      // Interconnect is byte adressable. Mem ctrller will convert this into word adressable for SRAM.
                                if (ARVALID && ARREADY)
                                    begin
                                        nextstate_r = s3;
                                        curtrdlength = length - 8'd64; // Only update this once handshake is done.
                                        curtrdaddr = src_addr + 32'd64;
                                        ARVALID = 1'b0;
                                    end
                                else 
                                    begin
                                        nextstate_r = s2;
                                    end        
                            end
                    end 
                s3: begin  // We are passing all 4 metadata one after other because our Fifo in mem ctrller have the capacity to hold 6 
                           // transfer metadata. At max we will send 4 instruction bcoz (256 byte) / (4 byte/beat) = (64 beats) / (16 beats/transfer) = 4 transfer so we are good.
                        ARADDR = curtrdaddr;
                        ARSIZE = 2;
                        ARBURST = 2'b01; // INCR BURST                           
                        ARVALID = 1'b1;  
                        if (curtrdlength <= 64)
                            begin
                                ARLEN = (curtrdlength/4) - 1;
                                if (ARVALID && ARREADY)
                                    begin
                                        nextstate_r = s4;
                                        ARVALID = 1'b0;
                                    end
                                else 
                                    begin
                                        nextstate_r = s3;
                                    end        
                            end
                        else
                            begin
                                ARLEN = 8'd15;
                                if (ARVALID && ARREADY)
                                    begin
                                        curtrdaddr = curtrdaddr + 32'd64;
                                        curtrdlength = curtrdlength - 8'd64;
                                        nextstate_r = s3;
                                    end
                                else 
                                    nextstate_r = s3;
                            end
                    end
               s4: begin
                    if (RLAST & RVALID & RREADY) // Even though RLAST can be asserted 4 times (max 4 transfer will be made) since we only enter this 
                      begin    // at last transfer, we check RLAST of last transfer, so we are good.
                        doneop_r = 1'b1;
                        nextstate_r = s0;
                      end  
                    else 
                        nextstate_r = s4;
                   end
            endcase        
      end
     
     always @(*)
        begin
             RREADY = !full && !rst;
             if(RREADY && RVALID)
                begin
                    wdata = RDATA;
                end
        end
        
//    WDATA, WSTRB,  WLAST, WVALID, WREADY,
        
    always @(*)
        begin
            case(state_w)
                p0:begin
                    if(!empty && strtop)
                        begin 
                            doneop_w = 1'b0;
                            nextstate_w = p6;
                            curtwraddr = dest_addr;
                            curtwrlength = count;
                        end            
                    else
                        nextstate_w = p0;
                    end
                p6: begin
                        AWADDR = curtwraddr;
                        AWLEN = count - 3'd1;
                        AWSIZE = 3'd2;
                        AWBURST = 2'b01; // INCR
                        nextstate_w = p1;
                        AWVALID = 1'b1;
                end
                p1:begin
                        if(AWVALID && AWREADY)
                            begin
                                AWVALID = 1'b0;
                                re = 1'b1; // This cycle "re" is enabled, Next cycle data will be available at FIFO o/p, Next Next cycle
                                nextstate_w = p2; // data can be used by dma to send to dest addr.
                            end
                        else 
                            nextstate_w = p1;
                    end
                p2:begin
                        if (curtwrlength == 8'd1)
                            begin
                                WLAST = 1'b1;
                            end
                        else 
                            WLAST = 1'b0;
                        re = 1'b0;
                        nextstate_w = p5;
                    end
                p5:begin                       
                        WDATA = rdata;
                        WSTRB = 4'd15;
                        WVALID = 1'b1; // Must be asserted only when you are ready with every value.
                        nextstate_w = p3;
                    end
                p3:begin   
                        if(WVALID && WREADY) 
                            begin
                                if(WLAST == 1'b1)
                                    begin
                                        if(doneop_r && empty) // Final Beat of Final Transfer.
                                            begin
                                                nextstate_w = p4;
                                                BREADY = 1'b1;
                                                WLAST = 1'b0;
                                                WVALID = 1'b0;
                                                re = 1'b0;
                                            end
                                         else
                                            begin  // Final Beat but not Final Transfer.
                                                WVALID = 1'b0;
                                                re = 1'b1;
                                                curtwrlength = count;
                                                curtwraddr = curtwraddr + 32'd4;
                                                BREADY = 1'b1;
                                                nextstate_w = p7;
                                            end
                                    end
                                else 
                                    begin
                                        curtwraddr = curtwraddr + 32'd4;
                                        curtwrlength = curtwrlength - 8'd1;
                                        nextstate_w = p2;
                                        re = 1'b1;
                                        WVALID = 1'b0;
                                    end
                            end
                        else    
                            nextstate_w = p3;
                    end
                p7:begin    
                        if(BREADY && BVALID)
                            begin
                                nextstate_w = p6;
                                BREADY = 1'b0;
                           end
                        else 
                            nextstate_w = p7;
                    end
                p4:begin    
                        if(BREADY && BVALID)
                            begin
                                doneop_w = 1'b1;
                                BREADY = 1'b0;
                                nextstate_w = p0;
                            end
                    end
            endcase
        end
        
    always @(posedge clk)
        begin
            if (rst)
                begin
                    state_r <= s0;
                    state_w <= p0;
                    doneop_r <= 1'b0;
                    doneop_w <= 1'b0;
                end
            else 
                begin
                    state_r <= nextstate_r;
                    state_w <= nextstate_w;
                end
        end  
        
   assign we =  (RREADY && RVALID) && (!rst); // RREADY already checks for FIFO to have space, henace no need for !full condition
// assign re = (WVALID && WREADY) && (!empty) && (!rst);
   
endmodule

// Startop, should it be maintained by the cpu throughout the process or should it just trigger once and then turn off.
// Latter requires changes in our architecture.


module dmatb;
    reg clk,rst,strtop; 
    reg [7:0] length; 
    reg [31:0] src_addr,dest_addr;
    wire  doneop_r,doneop_w;
 
    wire [31:0] AWADDR;
    wire [7:0] AWLEN;                   
    wire [2:0] AWSIZE;              
    wire [1:0] AWBURST;
    wire [3:0] AWID;
    wire AWVALID;
    reg AWREADY;
      
    wire [31:0] WDATA;
    wire [3:0] WSTRB;             
    wire WLAST, WVALID;
    reg WREADY;
    
    reg [1:0]BRESP;
    reg [3:0]BID;                  
    reg BVALID;
    wire BREADY;                     
     
    wire [31:0] ARADDR;
    wire [7:0] ARLEN;
    wire [2:0] ARSIZE;
    wire [1:0] ARBURST;               
    wire [3:0] ARID;
    wire ARVALID;
    reg ARREADY;
    
    wire RREADY;
    reg [31:0] RDATA;
    reg [1:0]RRESP;
    reg [3:0]RID;                        
    reg RLAST,RVALID;
    
    dma d1(clk,rst,strtop,length,src_addr,dest_addr,doneop_r,doneop_w,AWADDR,AWLEN, AWSIZE,AWBURST,AWID,AWVALID,AWREADY,WDATA,WSTRB,WLAST, WVALID,WREADY,BRESP,BID,BVALID,BREADY,ARADDR,ARLEN, ARSIZE,ARBURST,ARID,ARVALID,ARREADY,RREADY,RDATA,RRESP,RID,RLAST,RVALID);
    
    initial begin
        clk = 1'b0;
        rst = 1'b1;
        $monitor("%b | %b | %b | %b | %b |%b | %b | ",AWADDR,ARADDR,ARLEN, ARBURST, RREADY, d1.curtrdlength,d1.curtrdaddr);
        #19 rst = 1'b0;
        strtop = 1'b1; length = 8'd16;
        src_addr = 32'd19; dest_addr = 32'd50; #7 ARREADY = 1'b1;
        #15 strtop = 1'b0;
        #990 $finish;
    end
    always #5 clk = ~clk;
endmodule
