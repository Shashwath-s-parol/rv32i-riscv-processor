module risc(
    input clk,rst
    );
    
    wire [31:0] instruction,instruction_id,pc,pc_id,pc_ex,pc_mem,nextpc,pcplus4,pcplus4_id,pcplus4_ex,pcplus4_wb,pcplus4_mem,opa,opa_ex,opb,opb_ex,opb_mem,readvalue,readvalue_wb,
        immediate,immediate_ex,immediate_mem,immediate_wb,opa_id,opb_id,opaf,opbf,data,data_mem,datamemval,aludata_wb;
    wire [4:0] rs1, rs2, rd,rd_ex,rd_mem,rd_wb;
    wire [6:0] opcode,funct7,opcode_ex,opcode_mem;
    wire [2:0] funct3,sizectrl,sizectrl_ex,sizectrl_mem,sizectrl_wb;
    wire we,we_ex,we_mem,we_wb,alusrc,alusrc_ex,wedata,wedata_ex,wedata_mem,branchresult,flush,stall,opasrc,opasrc_ex;
    wire [1:0] datamemsig,pcsrc,pcsrc_ex,datamemsig_ex,datamemsig_mem,datamemsig_wb;
    wire [4:0] aluctrl,aluctrl_ex;
    wire [7:0] memra;

    nextpccalc npc1(pc,pc_ex,immediate_ex,data,branchresult,stall,pcsrc_ex,rst,nextpc);
    pc pc1(clk,rst,nextpc,pc);
    instrmem im1(pc[9:2],instruction);
    ifidreg pr1(clk,rst,stall,flush,instruction,pc,instruction_id,pc_id,pcplus4_id);
    instrdec id1(instruction_id,rs1,rs2,rd,opcode,funct7,funct3);
    ctrlunit c1(opcode,funct3,funct7,we,wedata,alusrc,opasrc,datamemsig,pcsrc,sizectrl,aluctrl);
    immgen i1(instruction_id,immediate); 
    dataregmux dr1(aludata_wb,readvalue_wb,pcplus4_wb,immediate_wb,datamemsig_wb,sizectrl_wb,datamemval); 
    regfile r1(we_wb,clk,datamemval,rd_wb,rs1,rs2,opa,opb);
    idexreg pr2(opa_id,opb_id,immediate,pc_id,rd,aluctrl,datamemsig,pcsrc,sizectrl,opcode,alusrc,
        opasrc,we,wedata,clk,rst,stall,flush,opa_ex,opb_ex,immediate_ex,pc_ex,pcplus4_ex,rd_ex,aluctrl_ex,datamemsig_ex,
        pcsrc_ex,sizectrl_ex,opcode_ex,alusrc_ex,opasrc_ex,we_ex,wedata_ex);
    datamemory d1(data_mem[7:0],wedata_mem,clk,sizectrl_mem,opb_mem,readvalue);
    stallcu s1(rs1,rs2,rd_ex,opcode_ex,stall);
    forwardmux fm1(data,opa,opb,readvalue,rs1,rs2,rd_ex,rd_mem,opcode_ex,opcode_mem,we_ex,we_mem,opa_id,opb_id);
    opamux oa1(opa_ex,pc_ex,opasrc_ex,opaf);
    alumux am1(alusrc_ex,opb_ex,immediate_ex,opbf);
    alu a1(opaf,opbf,aluctrl_ex,data,branchresult);
    assign flush = branchresult || (pcsrc_ex == 2'b10) || (pcsrc_ex == 2'b11);
    exmemreg pr3(clk,rst,we_ex,wedata_ex,datamemsig_ex,sizectrl_ex,rd_ex,opcode_ex,opb_ex,pc_ex,immediate_ex,
        data,we_mem,wedata_mem,datamemsig_mem,sizectrl_mem,rd_mem,opcode_mem,opb_mem,pc_mem,pcplus4_mem,immediate_mem,
        data_mem);
    memwbreg pr4(clk,rst,we_mem,datamemsig_mem,sizectrl_mem,rd_mem,readvalue,data_mem,immediate_mem,
        pc_mem,we_wb,datamemsig_wb,rd_wb,sizectrl_wb,readvalue_wb,aludata_wb,immediate_wb,pcplus4_wb); 

endmodule

module risctb;

    reg clk,reset;
    
    risc cpu1(clk,reset);
    
initial begin
//    cpu1.r1.registers[1] = 32'd95;
//    cpu1.r1.registers[2] = 32'd96;
//    cpu1.r1.registers[3] = 32'd4;
//    cpu1.r1.registers[4] = 32'd10;

    // cpu1.d1.datamem[100] = 32'd9;
    // cpu1.d1.datamem[101] = 32'd0;
    // cpu1.d1.datamem[102] = 32'd0;
    // cpu1.d1.datamem[103] = 32'd0;

    reset = 1'b1;
    clk = 1'b0;

    cpu1.pc1.pc = 32'd0;
//    cpu1.im1.instr_memory[0] = 32'b00000000101000000000000010010011;
//    cpu1.im1.instr_memory[1] = 32'b00000001010000000000000100010011;
//    cpu1.im1.instr_memory[2] = 32'b00000000001000001000000110110011;
//    cpu1.im1.instr_memory[3] = 32'b01000000000100011000001000110011;

//        $monitor(
//    "t=%0t PC=%h nextPC=%h instr=%h rst=%b",
//    $time, cpu1.pc, cpu1.nextpc,
//    cpu1.instruction, reset
//);
    #10 reset = 1'b0;   

    #900;

    $display("x1 = %0d", cpu1.r1.registers[1]);
    $display("x2 = %0d", cpu1.r1.registers[2]);
    $display("x3 = %0d", cpu1.r1.registers[3]);
    $display("x4 = %0d", cpu1.r1.registers[4]);
    $display("imm = %0d", cpu1.i1.immediate);
    $display("pc = %0d", cpu1.pc1.pc);

//     $display("mem = %0d", cpu1.d1.datamem[10]);
//     $display("mem = %0d", cpu1.d1.datamem[11]);
//     $display("mem = %0d", cpu1.d1.datamem[12]);
//     $display("mem = %0d", cpu1.d1.datamem[9]);

//    $display(
//        "t=%0t | ID: rs1=%d rs2=%d | EX: rd=%d opa=%d opb=%d | ALU=%d | stall=%b",
//        $time,
//        cpu1.rs1,
//        cpu1.rs2,
//        cpu1.rd_ex,
//        cpu1.opa_ex,
//        cpu1.opb_ex,
//        cpu1.data,
//        cpu1.stall
//    );
    
    #50 $finish;
end   
always #18 clk = ~clk;


endmodule




         /*                     Wrong output?
                                     ↓
                                Check expected behavior
                                     ↓
                                Check control signals
                                     ↓
                                Check inputs to module
                                     ↓
                                Check signal widths
                                     ↓
                                Check connectivity
                                     ↓
                                Check clock/reset
                                     ↓
                                Check combinational/sequential logic                                                                                */
