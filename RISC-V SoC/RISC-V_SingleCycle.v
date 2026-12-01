module risc(
    input clk,rst,
    input [31:0] instruction
    );
    
    wire [31:0] instruction_id,pc,nextpc,pcplus4,opa,opb,readvalue,immediate,
    opaf,opbf,data,datamemval,readdata2;
    wire [4:0] rs1, rs2, rd;
    wire [6:0] opcode,funct7;
    wire [2:0] funct3,sizectrl;
    wire we,alusrc,wedata,branchresult,opasrc,rstifid;
    wire [1:0] datamemsig,pcsrc;
    wire [4:0] aluctrl;
    wire [7:0] memra;

    assign pcplus4 = pc + 32'd4;
    nextpccalc npc1(pc,immediate,data,branchresult,pcsrc,nextpc);
    pc pc1(clk,rst,nextpc,pc);
    instrdec id1(instruction,rs1,rs2,rd,opcode,funct7,funct3);
    ctrlunit c1(opcode,funct3,funct7,we,wedata,alusrc,opasrc,datamemsig,pcsrc,sizectrl,aluctrl);
    immgen i1(instruction,immediate); 
    dataregmux dr1(data,readvalue,pcplus4,immediate,datamemsig,sizectrl,datamemval); 
    regfile r1(we,clk,datamemval,rd,rs1,rs2,opa,opb);
    datamemory d1(data[7:0],wedata,clk,sizectrl,opb,readvalue);
    opamux oa1(opa,pc,opasrc,opaf);
    alumux am1(alusrc,opb,immediate,opbf);
    alu a1(opaf,opbf,aluctrl,data,branchresult);
endmodule
