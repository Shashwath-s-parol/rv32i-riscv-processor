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

module risctb;

    reg clk,reset;
    reg [31:0] instruction;
    
    risc cpu1(clk,reset,instruction);
    
    initial begin
         cpu1.r1.registers[2] = 32'd6;        
         cpu1.r1.registers[3] = 32'd4;  
         reset = 1'b1; 
         clk = 1'b0; instruction = 32'b0000000_00011_00010_000_00101_0110011;
         cpu1.pc1.pc = 32'd0;
         #7 reset = 1'b0;
         #80 $display("Final Value is %d ",cpu1.a1.data);
             //$display("Final Value is %d ",cpu1.c1.sizectrl);
             //$display("Data Adress %d ",cpu1.a1.data[7:0]);
             $display("Val from mem into 10 = %0d",cpu1.r1.registers[5]);
             //$display("Val from mem into 11 = %0h",cpu1.d1.datamem[11]);
             //$display("Val from mem into 12 = %0h",cpu1.d1.datamem[12]);
             //$display("Val from mem into 13 = %0h",cpu1.d1.datamem[13]);
             //$display("adress = %0h",cpu1.d1.readvalue);
             //$monitor("x3 = %0b",cpu1.pc1.pc,$time);
             //$display("29 = %0b",cpu1.d1.datamem[29]);
             //$display("30 = %0b",cpu1.d1.datamem[30]);
             //$display("31 = %0b",cpu1.d1.datamem[31]);
             //$display("32 = %0b",cpu1.d1.datamem[32]);

         #4 $finish;
        end
        
     always #20 clk = ~clk;   
endmodule
