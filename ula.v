module ula (
    input [7:0] A, B,
    input [3:0] ALU_Sel,
    output reg [7:0] ALU_Out,
    output reg Zero_Flag,
    output reg Carry_Flag,
    output reg Overflow_Flag,
    output reg Error_Flag
);

    reg [8:0] soma;
    reg [15:0] produto;

    always @(*) begin

        ALU_Out = 0;
        Carry_Flag = 0;
        Overflow_Flag = 0;
        Error_Flag = 0;
        soma = 0;
        produto = 0;

        case (ALU_Sel)

            // Operacoes logicas
            4'b0000: ALU_Out = A & B;
            4'b0001: ALU_Out = ~(A & B);
            4'b0010: ALU_Out = A | B;
            4'b0011: ALU_Out = ~(A | B);
            4'b0100: ALU_Out = A ^ B;

            // Soma
            4'b0101: begin
                soma = {1'b0, A} + {1'b0, B};
                ALU_Out = soma[7:0];
                Carry_Flag = soma[8];
                Overflow_Flag = soma[8];
            end

            // Subtracao
            4'b0110: begin
                ALU_Out = A - B;
                Overflow_Flag = (A < B);
            end

            // Multiplicacao
            4'b0111: begin
                produto = {8'b0, A} * {8'b0, B};
                ALU_Out = produto[7:0];
                Overflow_Flag = (produto > 255);
            end

            // Divisao
            4'b1000: begin
                if (B == 0) begin
                    ALU_Out = 0;
                    Error_Flag = 1;
                end
                else
                    ALU_Out = A / B;
            end

            // Comparadores
            4'b1001: ALU_Out = (A >= B) ? 1 : 0;
            4'b1010: ALU_Out = (A <= B) ? 1 : 0;
            4'b1011: ALU_Out = (A == B) ? 1 : 0;

            // Codigos reservados
            default: ALU_Out = 0;

        endcase

        Zero_Flag = (ALU_Out == 0);

    end
endmodule