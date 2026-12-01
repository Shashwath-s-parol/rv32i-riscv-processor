// RV32I ALU Notes

// ALU (Arithmetic Logic Unit)
// Performs arithmetic and logical operations.
// It does NOT store data.

// Takes two 32-bit operands (opa, opb).
// Operation is selected by the ALU control signal.

// The ALU does NOT decode instructions.
// The instruction decoder generates the ALU control signal
// from opcode, funct3 and funct7.

// ALU is purely combinational logic.It computes regardless of clock
// Use always @(*) for combinational behavior.
// No clock is required.

// Every input change immediately updates the output.

// Typical RV32I operations:
// ADD
// SUB
// AND
// OR
// XOR
// SLL (Shift Left Logical)
// SRL (Shift Right Logical)
// SRA (Shift Right Arithmetic)
// SLT (Set Less Than - Signed)
// SLTU (Set Less Than - Unsigned)

// ALU outputs one 32-bit result.

// Later additions:
// Zero flag
// Overflow flag
// Carry flag (optional)
// Negative flag (optional)

// ALU never accesses memory.
// It only computes results.

module alu(
    input signed [31:0]opa,opb,
    input [4:0] ctrl,
    output reg signed[31:0] data,
    output reg branchresult
);
localparam ADD=5'b00001,SUB=5'b00010,ANDD=5'b00100,ORR=5'b00011,XORR=5'b00110,
         EQ=5'b01000,NEQ=5'b01001,LT=5'b01010, GE=5'b01011, SLL=5'B10000,SRL=5'b10001,
         SRA=5'b10010, SLT=5'b10100; 

always @(*)
    begin   
        data = 32'd0;
        branchresult = 1'b0;
        case(ctrl)
            ADD: data = opa + opb ;
            SUB: data = opa - opb ;
            ANDD: data = opa & opb ;
            ORR: data = opa | opb ;
            XORR: data = opa ^ opb;
            SLL: data = opa << opb[4:0];
            SRL: data = opa >> opb[4:0];
            SRA: data = opa >>> opb[4:0];
            SLT: data = ((opa < opb) ? 32'd1 : 32'd0);
            EQ: branchresult = (opa == opb);
            NEQ: branchresult = (opa != opb);
            LT: branchresult = (opa < opb);
            GE: branchresult = (opa >= opb);
            default:begin
                    data = 32'd0;
                    branchresult = 1'b0;
                end
        endcase
    end 
endmodule 

module tb;
reg [31:0] opa,opb;
reg [4:0] ctrl;
wire [31:0] data;

alu a1(opa,opb,ctrl,data);

initial begin
       $monitor("Opa:%b opb:%b ctrl:%b op:%b",opa,opb,ctrl,data);
       opa = 32'b1; opb = 32'b01010101010101010101010101010101; ctrl = 5'b001;
#10    ctrl = 5'b010;
 #10   ctrl = 5'b100;
#10    ctrl = 5'b011;
#10    ctrl = 5'b110;
#10    $finish;
    end

endmodule

//                      ALU Source Mux
// Purpose:
// - Selects the second operand for the ALU.
//
// Why is it needed?
// - R-type instructions use two register operands.
//     Example: add x5, x2, x3
//     Operand B = Register File Read Data 2
//
// - I-type, Load and Store instructions use an immediate.
//     Example: addi x5, x2, 10
//     Operand B = Immediate Generator Output
//
// Inputs:
// - regdata2     : Register File Read Data 2
// - immediate  : 32-bit Immediate from Immediate Generator
// - ALUSrc     : Control signal from Control Unit
//
// Output:
// - opb : Second ALU operand
//
// Truth Table:
// ALUSrc = 0 → opb = regdata2
// ALUSrc = 1 → opb = immediate
//
// Notes:
// - Operand A of the ALU comes directly from Register File Read Data 1.
// - This MUX only selects Operand B.
// - Pure combinational logic (assign or always @(*)). No clock required.


module alumux(
    input alusrc,
    input [31:0] opb,immediate,
    output wire [31:0]opbf
);
    assign opbf = alusrc ? immediate : opb;
endmodule

module dataregmux(
    input [31:0]aludata,memdata,pcplus4,immediate,
    input [1:0]datamemsig,
    input [2:0]sizectrl,
    output reg [31:0]datamemval
);
    always @(*)
        begin
            case(datamemsig)
                2'b00: datamemval = aludata;
                2'b01: datamemval = immediate;
                2'b10: begin
                    case(sizectrl)
                        3'b010 : datamemval = memdata;           
                        3'b001: datamemval = {{16{memdata[15]}}, memdata[15:0]};   
                        3'b000 : datamemval = {{24{memdata[7]}},memdata[7:0]};   
                        3'b100: datamemval = {24'd0,memdata[7:0]};    
                        3'b101: datamemval = {16'd0,memdata[15:0]};   
                        default: datamemval = memdata;
                    endcase
                    end
                2'b11: datamemval = pcplus4;
                default: datamemval = aludata;
            endcase
        end
endmodule

module nextpccalc(
    input [31:0]pc,pc_ex,offset,data,
    input branchresult,stall,
    input [1:0]pcsrc,
    input reset,
    output reg [31:0]nextpc
);
    always @(*)
        begin
            if (reset)
                nextpc = 32'd0;
            else if(stall)
                nextpc = pc;
            else if(branchresult)
                nextpc = pc_ex + offset;
            else if(pcsrc == 2'b11)  
                nextpc = data & 32'hFFFFFFFE;
            else if(pcsrc == 2'b10)  
                nextpc = pc_ex + offset;
            else 
                nextpc = pc + 32'd4;
        end
endmodule

module opamux(
    input [31:0] opa,pc,
    input opasrc,
    output reg [31:0]opaf
);

    always @(*)
        begin
            if (opasrc)
                opaf = pc;
            else
                opaf = opa;
        end
endmodule

  /*                    EX/MEM match? → use newest ALU result
                                      ↓ no
                        MEM/WB match? → use older writeback result
                                      ↓ no
                        Register file → use normal value                                 */
                        
module forwardmux(
    input [31:0]aluval,regval1,regval2,wbval,
    input [4:0] rs1,rs2,rdex,rdmem,
    input [6:0] opcode_ex,opcode_mem,
    input weex,wemem,
    output reg [31:0] opaval,opbval
);

    always@(*)
        begin
            if((rs1 == rdex) && (rdex != 0) && weex && opcode_ex != 7'b0000011)
                opaval = aluval;
            else if((rs1 == rdmem) && (rdmem != 0) && wemem && opcode_mem == 7'b0000011)
                opaval = wbval;                                   
            else
                opaval = regval1;
                
            if((rs2 == rdex) && (rdex != 0) && weex && opcode_ex != 7'b0000011)
                opbval = aluval;
            else if((rs2 == rdmem) && (rdmem != 0) && wemem && opcode_mem == 7'b0000011)
                opbval = wbval;
            else  
                opbval = regval2;
        end
endmodule

module stallcu(
    input [4:0] rs1,rs2,rdnext,
    input [6:0] opcode,
    output reg stall
);

    always @(*)
        begin
            if(((rdnext == rs1) || (rdnext == rs2)) && opcode == 7'b0000011 && rdnext != 0)
                stall = 1'b1;
            else
                stall = 1'b0;
        end
endmodule