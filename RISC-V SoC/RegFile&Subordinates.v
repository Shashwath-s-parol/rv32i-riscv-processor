// This Code contains Register File, Immediate Generator , Control Unit, Program Counter, Instruction Memory and Decoder, Data Memory

module regfile(
    input we,clk, 
    input [31:0] writedata,
    input [4:0] wa,ra1,ra2, // wa = Write Adress ra1,ra2 = Read Adress 1&2
    output reg [31:0] readdata1, readdata2
    );
    
    reg [31:0] registers [0:31];  
    always @(posedge clk)
        begin
            if (we && (wa != 5'd0))
                registers[wa] <= writedata;
        end      
     always @(*)
        begin
            readdata1 = ra1 ? registers[ra1] : 32'd0; // if ra !=0 o/p=reg val
            readdata2 = ra2 ? registers[ra2] : 32'd0; // if ra is 0 o/p = 0
        end           
endmodule


module pc(
    input clk,rst,
    input [31:0] nextpc,
    output reg [31:0] pc
);

    always @(posedge clk)
        begin
            if (rst)
                pc <= 32'd0;
            else
                begin
                    pc <= nextpc;
                end    
        end
endmodule


module instrmem(
    input [7:0] adress,
    output reg [31:0] instruction 
);

    reg [31:0] instr_memory[0:255];
    always @(*)
       instruction = instr_memory[adress]; 
endmodule


module instrdec(
    input [31:0] instr,
    output reg [4:0] rs1,rs2,rd,
    output reg [6:0] opcode,funct7,
    output reg [2:0] funct3
);

    always @(*)
        begin
            opcode = instr[6:0];
            rs1 = instr[19:15];
            rs2 = instr[24:20];
            rd = instr[11:7];
            funct3 = instr[14:12];
            funct7 = instr[31:25];
        end   
endmodule


module immgen(
    input [31:0] instr,
    output reg [31:0] immediate
);
       always @(*)
            begin
                case(instr[6:0])
                    7'b0010011: immediate = {{20{instr[31]}},instr[31:20]};
                    7'b0100011: immediate = {{20{instr[31]}}, instr[31:25],instr[11:7]};
                    7'b1100011: immediate = {{20{instr[31]}},instr[7],instr[30:25],instr[11:8],1'b0};
                    7'b1101111: immediate = {{12{instr[31]}},instr[19:12],instr[20],instr[30:21],1'b0};
                    7'b0110111: immediate = {instr[31:12], 12'b0};
                    7'b0010111: immediate = {instr[31:12], 12'b0};
                    default: immediate = {{20{instr[31]}},instr[31:20]} ;
                endcase                
            end    
endmodule


module ctrlunit(
    input [6:0] opcode,
    input [2:0] funct3,
    input [6:0] funct7,
    output reg we,wedata,alusrc,opasrc,
    output reg [1:0] datamemsig,pcsrc,
    output reg [2:0] sizectrl,
    output reg [4:0] aluctrl
);

    always @(*)
        begin
            opasrc = 1'b0;
            alusrc = 1'b1;
            we = 1'b1;
            pcsrc = 2'b00;
            sizectrl = 3'b000;
            datamemsig = 2'b00;
            case(opcode)
                7'b0110011: 
                         begin
                            alusrc = 1'b0;
                            wedata = 1'b0;
                            case(funct3)
                                3'b000:begin
                                        case(funct7)
                                            7'b0000000: aluctrl = 5'b00001;
                                            7'b0100000: aluctrl = 5'b00010;
                                            default: aluctrl = 5'b00001;
                                        endcase
                                    end
                                3'b100: aluctrl = 5'b00110;
                                3'b010: aluctrl = 5'b10100;
                                3'b110: aluctrl = 5'b00011;
                                3'b111: aluctrl = 5'b00100;    
                                3'b001: aluctrl = 5'b10000;
                                3'b101: begin
                                            case(funct7)
                                                7'b0000000:aluctrl = 5'b10001;
                                                7'b0100000:aluctrl = 5'b10010;
                                                default:aluctrl = 5'b10001;
                                            endcase
                                        end
                                default: aluctrl = 5'b00110;
                            endcase  
                        end
                7'b0010011: 
                         begin
                            wedata = 1'b0;
                            case(funct3)
                                3'b000: aluctrl = 5'b00001;
                                3'b001: aluctrl = 5'b10000;
                                3'b010: aluctrl = 5'b10100;
                                3'b100: aluctrl = 5'b00110;
                                3'b101: begin
                                            case(funct7)
                                                7'b0000000:aluctrl = 5'b10001;
                                                7'b0100000:aluctrl = 5'b10010;
                                                default:aluctrl = 5'b10001;
                                            endcase
                                        end
                                3'b110: aluctrl = 5'b00011;
                                3'b111: aluctrl = 5'b00100;
                                default: aluctrl = 5'b00110;
                            endcase  
                        end 
                7'b0100011: 
                         begin
                            we = 1'b0;
                            wedata = 1'b1;
                            aluctrl = 5'b00001;  
                            sizectrl = funct3;
                        end  
                7'b0000011: 
                         begin
                            datamemsig = 2'b10;
                            wedata = 1'b0;
                            aluctrl = 5'b00001;
                            sizectrl = funct3;
                        end 
                7'b1100011:
                        begin
                            we = 1'b0;
                            wedata = 1'b0;
                            alusrc = 1'b0;
                            datamemsig = 2'b00;
                            case(funct3)
                                3'b000: aluctrl = 5'b01000;
                                3'b001: aluctrl = 5'b01001;
                                3'b100: aluctrl = 5'b01010;
                                3'b101: aluctrl = 5'b01011;
                                default: aluctrl = 5'b00000;
                            endcase
                        end
                7'b1101111:
                        begin
                            wedata = 1'b0;
                            alusrc = 1'b0;
                            datamemsig = 2'b11;
                            aluctrl = 5'b00001;
                            pcsrc = 2'b10;
                        end
                7'b1100111:
                        begin
                            wedata = 1'b0;
                            datamemsig = 2'b11;
                            aluctrl = 5'b00001;
                            pcsrc = 2'b11;
                        end   
                   7'b0110011:
                        begin
                            wedata = 1'b0;
                            datamemsig = 2'b00;
                            aluctrl = 5'b10100;
                            alusrc = 1'b0;
                        end    
                   7'b0110111:
                        begin
                            wedata = 1'b0;
                            datamemsig = 2'b01;
                        end
                   7'b0010111:
                        begin
                            wedata = 1'b0;
                            datamemsig = 2'b00;
                            aluctrl = 5'b00001;
                            opasrc = 1'b1;
                        end         
            endcase
      end  
endmodule


module datamemory(
    input [7:0] adress,
    input we,clk,
    input [2:0] sizectrl,
    input [31:0] writevalue,
    output [31:0] readvalue
);
    
    reg [7:0] datamem [0:255];
    always @(posedge clk)
        begin
            if (we)
                case(sizectrl)
                    3'b000:datamem[adress] <= writevalue[7:0];
                    3'b001:begin
                            datamem[adress] <= writevalue[7:0];
                            datamem[adress+2'd1] <= writevalue[15:8];
                          end
                    3'b010:begin
                            datamem[adress] <= writevalue[7:0];
                            datamem[adress+1] <= writevalue[15:8];
                            datamem[adress+2]  <= writevalue[23:16];
                            datamem[adress+3] <= writevalue[31:24];
                         end
                endcase    
        end
        

    assign readvalue = {datamem[adress+2'b11],datamem[adress+2'b10],datamem[adress+1'b1],datamem[adress]};

endmodule
