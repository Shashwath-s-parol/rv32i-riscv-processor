module interconnect_axi(
    // MASTER-INTERCONNECT PORTS
    input clk,
    input [31:0] AWADDR_M1,
    input [7:0] AWLEN_M1,                   
    input [2:0] AWSIZE_M1,                // WRITE ADRESS CHANNEL - MASTER1
    input [1:0] AWBURST_M1,
    input [3:0] AWID_M1,
    input AWVALID_M1,
    output reg AWREADY_M1,
    
    input [31:0] AWADDR_M2,
    input [7:0] AWLEN_M2,                   
    input [2:0] AWSIZE_M2,                // WRITE ADRESS CHANNEL - MASTER2
    input [1:0] AWBURST_M2,
    input [3:0] AWID_M2,
    input AWVALID_M2,
    output reg AWREADY_M2,
      
    input [31:0] WDATA_M1,
    input [3:0] WSTRB_M1,                  // WRITE DATA CHANNEL - MASTER1
    input WLAST_M1, WVALID_M1,
    output reg WREADY_M1,
    
    input [31:0] WDATA_M2,
    input [3:0] WSTRB_M2,                  // WRITE DATA CHANNEL - MASTER2
    input WLAST_M2, WVALID_M2,
    output reg WREADY_M2,
    
    output reg [1:0]BRESP_M1,
    output reg [3:0]BID_M1,                     // WRITE RESPONSE CHANNEL 1
    output reg BVALID_M1,
    input BREADY_M1,   
    
    output reg [1:0]BRESP_M2,
    output reg [3:0]BID_M2,                     // WRITE RESPONSE CHANNEL 2 
    output reg BVALID_M2,
    input BREADY_M2,                       
     
    input [31:0] ARADDR_M1,
    input [7:0] ARLEN_M1,
    input [2:0] ARSIZE_M1,
    input [1:0] ARBURST_M1,               // READ ADRESS CHANNEL
    input [3:0] ARID_M1,
    input ARVALID_M1,
    output reg ARREADY_M1,
    
    input [31:0] ARADDR_M2,
    input [7:0] ARLEN_M2,
    input [2:0] ARSIZE_M2,
    input [1:0] ARBURST_M2,               // READ ADRESS CHANNEL
    input [3:0] ARID_M2,
    input ARVALID_M2,
    output reg ARREADY_M2,
    
    input RREADY_M1,
    output reg [31:0] RDATA_M1,
    output reg [1:0]RRESP_M1,
    output reg [3:0]RID_M1,                         // READ DATA CHANNEL
    output reg RLAST_M1,RVALID_M1,
    
    input RREADY_M2,
    output reg [31:0] RDATA_M2,
    output reg [1:0]RRESP_M2,
    output reg [3:0]RID_M2,                         // READ DATA CHANNEL
    output reg RLAST_M2,RVALID_M2,                      

    // SLAVE-INTERCONNECT PORTS
    
    output reg [31:0] AWADDR_S1,
    output reg [7:0] AWLEN_S1,                   
    output reg [2:0] AWSIZE_S1,                // WRITE ADRESS CHANNEL
    output reg [1:0] AWBURST_S1,
    output reg [3:0] AWID_S1,
    output reg AWVALID_S1,
    input AWREADY_S1,
    
    output reg [31:0] AWADDR_S2,
    output reg [7:0] AWLEN_S2,                   
    output reg [2:0] AWSIZE_S2,                // WRITE ADRESS CHANNEL
    output reg [1:0] AWBURST_S2,
    output reg [3:0] AWID_S2,
    output reg AWVALID_S2,
    input AWREADY_S2,
    
    output reg [31:0] AWADDR_S3,
    output reg [7:0] AWLEN_S3,                   
    output reg [2:0] AWSIZE_S3,                // WRITE ADRESS CHANNEL
    output reg [1:0] AWBURST_S3,
    output reg [3:0] AWID_S3,
    output reg AWVALID_S3,
    input AWREADY_S3,
      
    output reg [31:0] WDATA_S1,
    output reg [3:0] WSTRB_S1,                 // WRITE DATA CHANNEL
    output reg WLAST_S1, WVALID_S1,
    input WREADY_S1,
    
    output reg [31:0] WDATA_S2,
    output reg [3:0] WSTRB_S2,                 // WRITE DATA CHANNEL
    output reg WLAST_S2, WVALID_S2,
    input WREADY_S2,
    
    output reg [31:0] WDATA_S3,
    output reg [3:0] WSTRB_S3,                 // WRITE DATA CHANNEL
    output reg WLAST_S3, WVALID_S3,
    input WREADY_S3,
    
    input [1:0]BRESP_S1,
    input [3:0]BID_S1,                     // WRITE RESPONSE CHANNEL
    input BVALID_S1,
    output reg BREADY_S1,
    
    input [1:0]BRESP_S2,
    input [3:0]BID_S2,                     // WRITE RESPONSE CHANNEL
    input BVALID_S2,
    output reg BREADY_S2,  
      
    input [1:0]BRESP_S3,
    input [3:0]BID_S3,                     // WRITE RESPONSE CHANNEL
    input BVALID_S3,
    output reg BREADY_S3,                    
     
    output reg [31:0] ARADDR_S1,
    output reg [7:0] ARLEN_S1,
    output reg [2:0] ARSIZE_S1,
    output reg [1:0] ARBURST_S1,               // READ ADRESS CHANNEL
    output reg [3:0] ARID_S1,
    output reg ARVALID_S1,
    input ARREADY_S1,                    
     
    output reg [31:0] ARADDR_S2,
    output reg [7:0] ARLEN_S2,
    output reg [2:0] ARSIZE_S2,
    output reg [1:0] ARBURST_S2,               // READ ADRESS CHANNEL
    output reg [3:0] ARID_S2,
    output reg ARVALID_S2,
    input ARREADY_S2,                    
     
    output reg [31:0] ARADDR_S3,
    output reg [7:0] ARLEN_S3,
    output reg [2:0] ARSIZE_S3,
    output reg [1:0] ARBURST_S3,               // READ ADRESS CHANNEL
    output reg [3:0] ARID_S3,
    output reg ARVALID_S3,
    input ARREADY_S3,
    
    output reg RREADY_S1,
    input [31:0] RDATA_S1,
    input [1:0]RRESP_S1,
    input [3:0]RID_S1,                      // READ DATA CHANNEL
    input RLAST_S1,RVALID_S1,
    
    output reg RREADY_S2,
    input [31:0] RDATA_S2,
    input [1:0]RRESP_S2,
    input [3:0]RID_S2,                      // READ DATA CHANNEL
    input RLAST_S2,RVALID_S2,
    
    output reg RREADY_S3,
    input [31:0] RDATA_S3,
    input [1:0]RRESP_S3,
    input [3:0]RID_S3,                      // READ DATA CHANNEL
    input RLAST_S3,RVALID_S3  
);
    parameter s0 = 2'b00, s1 = 2'b01, s2 = 2'b10, s3 = 2'b11;
    
    reg [1:0] state,nextstate;
    reg re1,re2,we1,we2;
    wire full1,full2,empty1,empty2;
    wire [3:0] count1,count2;
    reg [31:0] wdatam1,wdatam2;
    reg [3:0] wstrb1,wstrb2;
    reg wlast1,wlast2;
    wire [36:0] wmd1,wmd2,wdata1,wdata2;
    reg M1S1_W,M1S1_R,M1S2_W,M1S2_R,M1S3_W,M1S3_R,M2S1_W,M2S1_R,M2S2_W,M2S2_R,M2S3_W,M2S3_R;
    
    assign wmd = {WDATA_M1,WSTRB_M1,WLAST_M1};
    assign wmd = {WDATA_M2,WSTRB_M2,WLAST_M2};
    
    fifo wdatabuf1(clk,rst,we1,re1,wmd1,wdata1,full1,empty1,count1);  // Write Data from Master 1 
    fifo wdatabuf2(clk,rst,we2,re2,wmd2,wdata2,full2,empty2,count2); // Write Data from Master 2
    
    // Look into this logic, is this FSM or something else. Calculation of nextstate should be in * block not posedge clk.
    always @(posedge clk)
        begin   
            state <= nextstate;
            case(state)
                s3:begin
                        if(M1S1_W)
                            begin
                                re1 <= (!empty1 && WREADY_S1);
                                nextstate <= s0;
                            end
                        else if(M1S2_W)
                            begin
                                re1 <= (!empty1 && WREADY_S2);
                                nextstate <= s0;
                            end
                        else if(M1S3_W)
                            begin
                                re1 <= (!empty1 && WREADY_S3);
                                nextstate <= s0;
                            end
                        else if(M2S1_W)
                            begin
                                re2 <= (!empty2 && WREADY_S1);
                                nextstate <= s0;
                            end
                        else if(M2S2_W)
                            begin
                                re2 <= (!empty2 && WREADY_S2);
                                nextstate <= s0;
                            end
                        else if(M2S3_W)
                            begin
                                re2 <= (!empty2 && WREADY_S3);
                                nextstate <= s0;
                            end
                        else    
                            nextstate <= s3;
                   end
                s0:begin
                        if(re1)
                           nextstate <= s1;
                        else if(re2)
                            nextstate <= s2;
                        else
                            nextstate <= s3;
                    end
                s1:begin
                        wdatam1 <= wdata1[36:5];
                        wstrb1 <= wdata1[4:1];
                        wlast1 <= wdata1[0];
                        re1 <= 1'b0;
                        if(re2)
                            nextstate <= s2;
                        else
                            nextstate <= s3;
                   end
                s2:begin
                        wdatam2 <= wdata2[36:5];
                        wstrb2 <= wdata2[4:1];
                        wlast2 <= wdata2[0];
                        re2 <= 1'b0;
                        if(re1)
                            nextstate <= s1;
                        else
                            nextstate <= s3;
                   end
                  default:nextstate <= s3; 
            endcase
        end
        
    always @(posedge clk)
        begin   
            we1 <= (!full1 && WVALID_M1);
            we2 <= (!full2 && WVALID_M2);
            // OWNERSHIP ASSIGNMENT MASTER-1 WRITE
            if(AWADDR_M1 < 32'd330)
                begin
                    if(((AWVALID_M1 && AWREADY_S1)) && !M2S1_W)
                        begin   
                            M1S1_W <= 1'b1;
                        end
                    if(BVALID_S1 && BREADY_M1)
                        M1S1_W <= 1'b0;
                end
            else if(AWADDR_M1 < 32'd660)
                begin
                    if(((AWVALID_M1 && AWREADY_S2)) && !M2S2_W)
                        begin   
                            M1S2_W <= 1'b1;
                        end
                    if(BVALID_S2 && BREADY_M1)
                        M1S2_W <= 1'b0;
                end
            else
                begin
                    if(((AWVALID_M1 && AWREADY_S3)) && !M2S3_W)
                        begin   
                            M1S3_W <= 1'b1;
                        end
                    if(BVALID_S3 && BREADY_M1)
                        M1S3_W <= 1'b0;
                end
                
            // OWNERSHIP ASSIGNMENT MASTER-1 READ
            if(ARADDR_M1 < 32'd330)
                begin
                    if((ARVALID_M1 && ARREADY_S1) && !M1S1_R)
                        M1S1_R <= 1'b1;
                    if(RREADY_M1 && RVALID_S1 && RLAST_S1)
                        M1S1_R <= 1'b0;
                end
            else if(ARADDR_M1 < 32'd660)
                begin
                    if((ARVALID_M1 && ARREADY_S2) && !M2S2_R)
                        M1S2_R <= 1'b1;
                    if(RREADY_M1 && RVALID_S2 && RLAST_S2)
                        M1S2_R <= 1'b0;
                end
            else
                begin
                    if((ARVALID_M1 && ARREADY_S3) && !M2S3_R)
                        M1S3_R <= 1'b1;
                    if(RREADY_M1 && RVALID_S3 && RLAST_S3)
                        M1S3_R <= 1'b0;
                end
                
            // OWNERSHIP ASSIGNMENT MASTER-2 WRITE
            if(AWADDR_M2 < 32'd330)
                begin
                    if(AWVALID_M2 && AWREADY_S1 && (M2S1_W == 1'b0))
                        M2S1_W <= 1'b1;
                    if(BVALID_S1 && BREADY_M2)
                        M2S1_W <= 1'b0;
                end
            else if(AWADDR_M2 < 32'd660)
                begin
                    if(AWVALID_M2 && AWREADY_S2 && !M2S2_W)
                        M2S2_W <= 1'b1;
                    if(BVALID_S2 && BREADY_M2)
                        M2S2_W <= 1'b0;
                end
            else
                begin
                    if(AWVALID_M2 && AWREADY_S3 && !M2S3_W)
                        M2S3_W <= 1'b1;
                    if(BVALID_S3 && BREADY_M2)
                        M2S3_W <= 1'b0;
                end
                
            // OWNERSHIP ASSIGNMENT MASTER-2 READ
            if(ARADDR_M2 < 32'd330)
                begin
                    if((ARVALID_M2 && ARREADY_S1) && !M1S1_R)
                        M2S1_R <= 1'b1;
                    if(RREADY_M2 && RVALID_S1 && RLAST_S1)
                        M2S1_R <= 1'b0;
                end
            else if(ARADDR_M2 < 32'd660)
                begin
                    if((ARVALID_M2 && ARREADY_S2) && !M1S2_R)
                        M2S2_R <= 1'b1;
                    if(RREADY_M2 && RVALID_S2 && RLAST_S2)
                        M2S2_R <= 1'b0;
                end
            else
                begin
                    if((ARVALID_M2 && ARREADY_S3) && !M1S3_R)
                        M2S3_R <= 1'b1;
                    if(RREADY_M2 && RVALID_S3 && RLAST_S3)
                        M2S3_R <= 1'b0;
                end
        end
        
    always @(*)
        begin
            // M1 WRITE 
            if(M1S1_W)
                begin
                    AWVALID_S1 = AWVALID_M1;         
                    AWREADY_M1 = AWREADY_S1;
                    WVALID_S1 = WVALID_M1; 
                    WREADY_M1 = WREADY_S1;
                    BVALID_M1 = BVALID_S1;   
                    BREADY_S1 = BREADY_M1;
                    if (AWVALID_M1 && AWREADY_S1)
                        begin
                           AWADDR_S1 = AWADDR_M1;
                           AWLEN_S1 = AWLEN_M1;
                           AWSIZE_S1 = AWSIZE_M1;
                           AWBURST_S1 = AWBURST_M1;
                           AWID_S1 = AWID_M1; 
                        end
                     if (WVALID_M1 && WREADY_S1)
                        begin
                            WDATA_S1 = wdatam1;
                            WSTRB_S1 = wstrb1;
                            WLAST_S1 = wlast1;
                        end
                     if (BVALID_S1 && BREADY_M1)
                        begin
                            BRESP_M1 = BRESP_S1;
                            BID_M1 = BID_S1;
                        end
                 end 
            else if(M1S2_W)
                  begin
                    AWVALID_S2 = AWVALID_M1;         
                    AWREADY_M1 = AWREADY_S2;
                    WVALID_S2 = WVALID_M1; 
                    WREADY_M1 = WREADY_S2;
                    BVALID_M1 = BVALID_S2;   
                    BREADY_S2 = BREADY_M1;                    
                    if (AWVALID_M1 && AWREADY_S2)
                        begin
                           AWADDR_S2 = AWADDR_M1;
                           AWLEN_S2 = AWLEN_M1;
                           AWSIZE_S2 = AWSIZE_M1;
                           AWBURST_S2 = AWBURST_M1;
                           AWID_S2 = AWID_M1; 
                        end
                     if (WVALID_M1 && WREADY_S2)
                        begin
                            WDATA_S2 = wdatam1;
                            WSTRB_S2 = wstrb1;
                            WLAST_S2 = wlast1;
                        end
                     if (BVALID_S2 && BREADY_M1)
                        begin
                            BRESP_M1 = BRESP_S2;
                            BID_M1 = BID_S2;
                        end
                end
           else if(M1S3_W)
                 begin
                    AWADDR_S3 = AWADDR_M1;
                    AWLEN_S3 = AWLEN_M1;
                    AWSIZE_S3 = AWSIZE_M1;
                    AWBURST_S3 = AWBURST_M1;
                    AWID_S3 = AWID_M1;                   
                    if (AWVALID_M1 && AWREADY_S3)
                        begin
                           AWADDR_S3 = AWADDR_M1;
                           AWLEN_S3 = AWLEN_M1;
                           AWSIZE_S3 = AWSIZE_M1;
                           AWBURST_S3 = AWBURST_M1;
                           AWID_S3 = AWID_M1; 
                        end
                     if (WVALID_M1 && WREADY_S3)
                        begin
                            WDATA_S3 = wdatam1;
                            WSTRB_S3 = wstrb1;
                            WLAST_S3 = wlast1;
                        end
                     if (BVALID_S3 && BREADY_M1)
                        begin
                            BRESP_M1 = BRESP_S3;
                            BID_M1 = BID_S3;
                        end
                end 
                
            // F1RST MASTER READ PART
                     
            if(M1S1_R)
                begin   
                     ARVALID_S1 = ARVALID_M1;
                     ARREADY_M1 = ARREADY_S1; 
                     RVALID_M1 = RVALID_S1;
                     RREADY_S1 = RREADY_M1;
                     if (ARVALID_M1 && ARREADY_S1)
                        begin
                            ARADDR_S1 = ARADDR_M1;
                            ARLEN_S1 = ARLEN_M1;
                            ARSIZE_S1 = ARSIZE_M1;
                            ARBURST_S1 = ARBURST_M1;
                            ARID_S1 = ARID_M1;
                        end
                     if (RREADY_M1 && RVALID_S1)
                        begin
                            RDATA_M1 = RDATA_S1;
                            RRESP_M1 = RRESP_S1;
                            RID_M1 = RID_S1;
                            RLAST_M1 = RLAST_S1;  
                        end
                end
            else if(M1S2_R)
                  begin
                    ARVALID_S2 = ARVALID_M1;
                    ARREADY_M1 = ARREADY_S2; 
                    RVALID_M1 = RVALID_S2;
                    RREADY_S2 = RREADY_M1;
                    if (ARVALID_M1 && ARREADY_S2)
                        begin
                            ARADDR_S2 = ARADDR_M1;
                            ARLEN_S2 = ARLEN_M1;
                            ARSIZE_S2 = ARSIZE_M1;
                            ARBURST_S2 = ARBURST_M1;
                            ARID_S2 = ARID_M1;
                        end
                     if (RREADY_M1 && RVALID_S2)
                        begin
                            RDATA_M1 = RDATA_S2;
                            RRESP_M1 = RRESP_S2;
                            RID_M1 = RID_S2;
                            RLAST_M1 = RLAST_S2;
                        end
                end
           else if(M1S3_R)
                begin
                     ARVALID_S3 = ARVALID_M1;
                     ARREADY_M1 = ARREADY_S3; 
                     RVALID_M1 = RVALID_S3;
                     RREADY_S3 = RREADY_M1;
                     if (ARVALID_M1 && ARREADY_S3)
                        begin
                            ARADDR_S3 = ARADDR_M1;
                            ARLEN_S3 = ARLEN_M1;
                            ARSIZE_S3 = ARSIZE_M1;
                            ARBURST_S3 = ARBURST_M1;
                            ARID_S3 = ARID_M1;
                        end
                     if (RREADY_M1 && RVALID_S3)
                        begin
                            RDATA_M1 = RDATA_S3;
                            RRESP_M1 = RRESP_S3;
                            RID_M1 = RID_S3;
                            RLAST_M1 = RLAST_S3;  
                        end
                end 
                
            // SECOND MASTER WRITE PART
            
            if (M2S1_W)
                     begin
                        AWVALID_S1 = AWVALID_M2;         
                        AWREADY_M2 = AWREADY_S1;
                        WVALID_S1 = WVALID_M2; 
                        WREADY_M2 = WREADY_S1;
                        BVALID_M2 = BVALID_S1;   
                        BREADY_S1 = BREADY_M2;
                        if (AWVALID_M2 && AWREADY_S1)
                        begin
                           AWADDR_S1 = AWADDR_M2;
                           AWLEN_S1 = AWLEN_M2;
                           AWSIZE_S1 = AWSIZE_M2;
                           AWBURST_S1 = AWBURST_M2;
                           AWID_S1 = AWID_M2; 
                        end
                     if (WVALID_M2 && WREADY_S1)
                        begin
                            WDATA_S1 = wdatam2;
                            WSTRB_S1 = wstrb2;
                            WLAST_S1 = wlast2;
                        end
                     if (BVALID_S1 && BREADY_M2)
                        begin
                            BRESP_M2 = BRESP_S1;
                            BID_M2 = BID_S1;
                        end
                  end
                else if (M2S2_W)
                    begin
                        AWVALID_S2 = AWVALID_M2;         
                        AWREADY_M2 = AWREADY_S2;
                        WVALID_S2 = WVALID_M2; 
                        WREADY_M2 = WREADY_S2;
                        BVALID_M2 = BVALID_S2;   
                        BREADY_S2 = BREADY_M2;                        
                        if (AWVALID_M2 && AWREADY_S2)
                        begin
                           AWADDR_S2 = AWADDR_M2;
                           AWLEN_S2 = AWLEN_M2;
                           AWSIZE_S2 = AWSIZE_M2;
                           AWBURST_S2 = AWBURST_M2;
                           AWID_S2 = AWID_M2; 
                        end
                     if (WVALID_M2 && WREADY_S2)
                        begin
                            WDATA_S2 = wdatam2;
                            WSTRB_S2 = wstrb2;
                            WLAST_S2 = wlast2;
                        end
                     if (BVALID_S2 && BREADY_M2)
                        begin
                            BRESP_M2 = BRESP_S2;
                            BID_M2 = BID_S2;
                        end
                  end
                else if(M2S3_W)
                    begin
                        AWVALID_S3 = AWVALID_M2;         
                        AWREADY_M2 = AWREADY_S3;
                        WVALID_S3 = WVALID_M2; 
                        WREADY_M2 = WREADY_S3;
                        BVALID_M2 = BVALID_S3;   
                        BREADY_S3 = BREADY_M2;                        
                     if (AWVALID_M2 && AWREADY_S3)
                        begin
                           AWADDR_S3 = AWADDR_M2;
                           AWLEN_S3 = AWLEN_M2;
                           AWSIZE_S3 = AWSIZE_M2;
                           AWBURST_S3 = AWBURST_M2;
                           AWID_S3 = AWID_M2; 
                        end
                     if (WVALID_M2 && WREADY_S3)
                        begin
                            WDATA_S3 = wdatam2;
                            WSTRB_S3 = wstrb2;
                            WLAST_S3 = wlast2;
                        end
                     if (BVALID_S3 && BREADY_M2)
                        begin
                            BRESP_M2 = BRESP_S3;
                            BID_M2 = BID_S3;
                        end
               end
           
           // SECOND MASTER READ PART
           
           if (M2S1_R)
                    begin
                        ARVALID_S1 = ARVALID_M2;
                        ARREADY_M2 = ARREADY_S1; 
                        RVALID_M2 = RVALID_S1;
                        RREADY_S1 = RREADY_M2;                        
                     if (ARVALID_M2 && ARREADY_S1)
                        begin
                            ARADDR_S1 = ARADDR_M2;
                            ARLEN_S1 = ARLEN_M2;
                            ARSIZE_S1 = ARSIZE_M2;
                            ARBURST_S1 = ARBURST_M2;
                            ARID_S1 = ARID_M2;
                        end
                     if (RREADY_M2 && RVALID_S1)
                        begin
                            RDATA_M2 = RDATA_S1;
                            RRESP_M2 = RRESP_S1;
                            RID_M2 = RID_S1;
                            RLAST_M2 = RLAST_S1;  
                        end
                  end
            else if (M2S2_R)
                    begin
                        ARVALID_S2 = ARVALID_M2;
                        ARREADY_M2 = ARREADY_S2; 
                        RVALID_M2 = RVALID_S2;
                        RREADY_S2 = RREADY_M2;                        
                     if (ARVALID_M2 && ARREADY_S2)
                        begin
                            ARADDR_S2 = ARADDR_M2;
                            ARLEN_S2 = ARLEN_M2;
                            ARSIZE_S2 = ARSIZE_M2;
                            ARBURST_S2 = ARBURST_M2;
                            ARID_S2 = ARID_M2;
                        end
                     if (RREADY_M2 && RVALID_S2)
                        begin
                            RDATA_M2 = RDATA_S2;
                            RRESP_M2 = RRESP_S2;
                            RID_M2 = RID_S2;
                            RLAST_M2 = RLAST_S2; 
                        end
                  end
                else if(M2S3_R)
                    begin
                        ARVALID_S3 = ARVALID_M2;
                        ARREADY_M2 = ARREADY_S3; 
                        RVALID_M2 = RVALID_S3;
                        RREADY_S3 = RREADY_M2;                        
                     if (ARVALID_M2 && ARREADY_S3)
                        begin
                            ARADDR_S3 = ARADDR_M2;
                            ARLEN_S3 = ARLEN_M2;
                            ARSIZE_S3 = ARSIZE_M2;
                            ARBURST_S3 = ARBURST_M2;
                            ARID_S3 = ARID_M2;
                        end
                     if (RREADY_M2 && RVALID_S3)
                        begin
                            RDATA_M2 = RDATA_S3;
                            RRESP_M2 = RRESP_S3;
                            RID_M2 = RID_S3;
                            RLAST_M2 = RLAST_S3;  
                        end
               end
        end  
endmodule