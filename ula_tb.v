`timescale 1ns/1ps

module testbench;

    reg [7:0] A, B;
    reg [3:0] ALU_Sel;

    wire [7:0] ALU_Out;
    wire Zero_Flag;
    wire Carry_Flag;
    wire Overflow_Flag;
    wire Error_Flag;

    integer aprovados = 0;
    integer reprovados = 0;

    // Instancia da ULA
    ula dut (
        .A(A),
        .B(B),
        .ALU_Sel(ALU_Sel),
        .ALU_Out(ALU_Out),
        .Zero_Flag(Zero_Flag),
        .Carry_Flag(Carry_Flag),
        .Overflow_Flag(Overflow_Flag),
        .Error_Flag(Error_Flag)
    );

    // Funcao auxiliar de teste
    task testar;

        input [3:0] operacao;
        input [7:0] valorA;
        input [7:0] valorB;
        input [7:0] esperado;
        input [3:0] flags;

        begin
            ALU_Sel = operacao;
            A = valorA;
            B = valorB;

            #10;

            if ((ALU_Out === esperado) &&
                ({Zero_Flag, Carry_Flag,
                  Overflow_Flag, Error_Flag}
                  === flags)) begin

                aprovados = aprovados + 1;

                $display("PASSOU | OP=%b A=%d B=%d Saida=%d",
                         ALU_Sel, A, B, ALU_Out);

            end
            else begin

                reprovados = reprovados + 1;

                $display("FALHOU | OP=%b A=%d B=%d Saida=%d Esperado=%d",
                         ALU_Sel, A, B, ALU_Out, esperado);

            end
        end

    endtask

    initial begin

        $dumpfile("ula.vcd");
        $dumpvars(0, testbench);

        // Ordem das flags: Zero, Carry, Overflow, Error

        // Operacoes logicas
        testar(4'b0000, 12, 10, 8,   4'b0000);
        testar(4'b0001, 12, 10, 247, 4'b0000);
        testar(4'b0010, 12, 10, 14,  4'b0000);
        testar(4'b0011, 12, 10, 241, 4'b0000);
        testar(4'b0100, 12, 10, 6,   4'b0000);

        // Operacoes aritmeticas
        testar(4'b0101, 25, 17, 42, 4'b0000);
        testar(4'b0110, 25, 17, 8,  4'b0000);
        testar(4'b0111, 7,  6,  42, 4'b0000);
        testar(4'b1000, 20, 3,  6,  4'b0000);

        // Comparacoes
        testar(4'b1001, 9, 7, 1, 4'b0000);
        testar(4'b1010, 7, 9, 1, 4'b0000);
        testar(4'b1011, 7, 7, 1, 4'b0000);

        // Casos especiais
        testar(4'b0101, 250, 20, 14, 4'b0110);
        testar(4'b0101, 255, 1,  0,  4'b1110);
        testar(4'b0110, 5,   9,  252,4'b0010);
        testar(4'b0110, 7,   7,  0,  4'b1000);
        testar(4'b0111, 20,  15, 44, 4'b0010);
        testar(4'b0111, 16,  16, 0,  4'b1010);
        testar(4'b1000, 3,   20, 0,  4'b1000);
        testar(4'b1000, 20,  0,  0,  4'b1001);

        // Comparacoes adicionais
        testar(4'b1001, 7, 9, 0, 4'b1000);
        testar(4'b1001, 7, 7, 1, 4'b0000);
        testar(4'b1010, 9, 7, 0, 4'b1000);
        testar(4'b1010, 7, 7, 1, 4'b0000);
        testar(4'b1011, 7, 8, 0, 4'b1000);

        // Codigos reservados
        testar(4'b1100, 12, 10, 0, 4'b1000);
        testar(4'b1101, 12, 10, 0, 4'b1000);
        testar(4'b1110, 12, 10, 0, 4'b1000);
        testar(4'b1111, 12, 10, 0, 4'b1000);

        $display("-------------------------");
        $display("Aprovados: %d", aprovados);
        $display("Reprovados: %d", reprovados);

        $finish;

    end

endmodule