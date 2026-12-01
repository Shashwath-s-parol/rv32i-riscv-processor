// This file contains codes of 4 - Pipeline Registers

module ifidreg(
    input clk,rst,stall,flush,
    input [31:0]instruction_in,pc_in,
    output reg [31:0] instruction_out,pc_out,pcplus4_out
     );
     
     always @(posedge clk or posedge rst)
        begin
            if (rst || flush)
                begin
                    instruction_out <= 32'd0;
                    pc_out <= 32'd0;
                    pcplus4_out <= 32'd0;
                end
            else if(stall)
                begin
                    // Doing Nothing like this will hold the vlaue
                end
             else  begin
                    instruction_out <= instruction_in;
                    pc_out <= pc_in;
                    pcplus4_out <= pc_in + 32'd4;
                end
        end
endmodule


module idexreg(
    input [31:0] opa_in,opb_in,immediate_in,pc_in,
    input [4:0] rd_in,aluctrl_in,
    input [1:0] datamemsig_in,pcsrc_in,
    input [2:0] sizectrl_in,
    input [6:0] opcode_in,
    input alusrc_in,opasrc_in,we_in,wedata_in,clk,rst,stall,flush,
    output reg [31:0] opa_out,opb_out,immediate_out,pc_out,pcplus4_out,
    output reg [4:0] rd_out,aluctrl_out,
    output reg [1:0] datamemsig_out,pcsrc_out,
    output reg [2:0]sizectrl_out,
    output reg [6:0] opcode_out,
    output reg alusrc_out,opasrc_out,we_out,wedata_out
    );
    
always @(posedge clk or posedge rst)
   begin
        if (rst || stall || flush)
            begin
                opa_out <= 32'd0;
                opb_out <= 32'd0;
                immediate_out  <= 32'd0;
                pc_out <= 32'd0;
                pcplus4_out <= 32'd0;
                pcsrc_out <= 2'd0;
                rd_out <= 5'd0;
                opcode_out <= 7'd0;
                aluctrl_out <= 5'd0;
                alusrc_out <= 1'b0;
                opasrc_out <= 1'b0;
                we_out <= 1'b0;
                wedata_out <= 1'b0;
                datamemsig_out <= 2'd0;
                sizectrl_out <= 3'd0;
            end
        else
            begin
                opa_out       <= opa_in;
                opb_out       <= opb_in;
                immediate_out <= immediate_in;
                pc_out        <= pc_in;
                pcplus4_out   <= pc_in + 32'd4;
                pcsrc_out     <= pcsrc_in;
                rd_out        <= rd_in;
                aluctrl_out   <= aluctrl_in;
                opcode_out    <= opcode_in;
                alusrc_out    <= alusrc_in;
                opasrc_out    <= opasrc_in;
                we_out        <= we_in;
                wedata_out    <= wedata_in;
                datamemsig_out <= datamemsig_in;
                sizectrl_out   <= sizectrl_in;
            end
    end
endmodule


module exmemreg(
    input clk,rst,we_in,wedata_in,
    input [1:0] datamemsig_in,
    input [2:0] sizectrl_in,
    input [4:0] rd_in,
    input [6:0] opcode_in,
    input [31:0] writevalue_in,pc_in,immediate_in,dataadress_in,
    output reg we_out,wedata_out,
    output reg [1:0] datamemsig_out,
    output reg [2:0] sizectrl_out,
    output reg [4:0] rd_out,
    output reg [6:0] opcode_out,
    output reg [31:0] writevalue_out,pc_out,pcplus4_out,immediate_out,dataadress_out
);

    always @(posedge clk or posedge rst)
    begin
        if (rst)
            begin
                we_out         <= 1'b0;
                wedata_out     <= 1'b0;
                datamemsig_out <= 2'd0;
                sizectrl_out   <= 3'd0;
                rd_out         <= 5'd0;
                writevalue_out <= 32'd0;
                opcode_out     <= 7'd0;
                pc_out         <= 32'd0;
                pcplus4_out    <= 32'd0;
                immediate_out  <= 32'd0;
                dataadress_out <= 32'd0;
            end
        else
            begin
                we_out         <= we_in;
                wedata_out     <= wedata_in;
                datamemsig_out <= datamemsig_in;
                sizectrl_out   <= sizectrl_in;
                rd_out         <= rd_in;
                opcode_out     <= opcode_in;
                writevalue_out <= writevalue_in;
                pc_out         <= pc_in;
                pcplus4_out    <= pc_in + 32'd0;
                immediate_out  <= immediate_in;
                dataadress_out <= dataadress_in;
            end
    end
endmodule


module memwbreg(
    input clk,rst,we_in,
    input [1:0] datamemsig_in,
    input [2:0] sizectrl_in,
    input [4:0] rd_in,
    input [31:0] readvalue_in,aludata_in,immediate_in,pc_in,
    output reg we_out,
    output reg [1:0] datamemsig_out,
    output reg [4:0] rd_out,
    output reg [2:0] sizectrl_out,
    output reg [31:0] readvalue_out,aludata_out,immediate_out,pcplus4_out
);

        always @(posedge clk or posedge rst)
        begin
            if (rst)
                begin
                    we_out          <= 1'b0;
                    datamemsig_out  <= 2'd0;
                    rd_out          <= 5'd0;
                    readvalue_out   <= 32'd0;
                    aludata_out     <= 32'd0;
                    sizectrl_out    <= 3'd0;
                    immediate_out   <= 32'd0;
                    pcplus4_out     <= 32'd0;
                end
            else
                begin
                    we_out          <= we_in;
                    datamemsig_out  <= datamemsig_in;
                    rd_out          <= rd_in;
                    readvalue_out   <= readvalue_in;
                    sizectrl_out    <= sizectrl_in;
                    aludata_out     <= aludata_in;
                    immediate_out   <= immediate_in;
                    pcplus4_out     <= pc_in + 32'd4;
                end
        end 
endmodule
