"use strict";

const defaultPrograms = {
  c: `#include <stdio.h>
#define N 10

// @janela matriz topo esquerda lado
int quadrado_de_uns(int matriz[][N], int topo, int esquerda, int lado) {
    int fim_linha = topo + lado;
    int fim_coluna = esquerda + lado;
    for (int linha = topo; linha < fim_linha; linha++) {
        for (int coluna = esquerda; coluna < fim_coluna; coluna++) {
            if (matriz[linha][coluna] == 0) {
                return 0;
            }
        }
    }
    return 1;
}

int main(void) {
    int matriz[N][N] = {
        {1, 0, 1, 1, 0, 1, 0, 1, 0, 1},
        {1, 1, 0, 1, 0, 0, 1, 1, 0, 0},
        {0, 1, 1, 0, 1, 1, 0, 1, 1, 0},
        {1, 0, 1, 0, 1, 1, 1, 1, 0, 1},
        {0, 1, 0, 1, 1, 1, 1, 1, 1, 0},
        {1, 1, 1, 0, 1, 1, 1, 1, 0, 1},
        {1, 1, 0, 0, 1, 1, 1, 1, 1, 0},
        {0, 1, 1, 1, 0, 1, 1, 0, 1, 1},
        {1, 0, 1, 0, 1, 0, 1, 1, 0, 1},
        {0, 1, 0, 1, 1, 0, 0, 1, 1, 0}
    };

    int maior = 0, melhor_topo = 0, melhor_esquerda = 0;

    // Testa todas as posições de cada tamanho, começando por 1 × 1.
    for (int lado = 1; lado <= N; lado++) {
        int ultimo = N - lado;
        int encontrou = 0;
        for (int topo = 0; topo <= ultimo; topo++) {
            for (int esquerda = 0; esquerda <= ultimo; esquerda++) {
                if (quadrado_de_uns(matriz, topo, esquerda, lado) && !encontrou) {
                    encontrou = 1;
                    melhor_topo = topo;
                    melhor_esquerda = esquerda;
                }
            }
        }
        // Uma janela maior conteria uma janela válida deste tamanho.
        if (!encontrou) break;
        maior = lado;
    }

    if (maior > 0) {
        // O enunciado numera linhas e colunas a partir de 1.
        printf("(%d,%d) (%d,%d)\\n",
               melhor_topo + 1, melhor_esquerda + 1,
               melhor_topo + maior, melhor_esquerda + maior);
    } else {
        printf("A matriz não contém 1.\\n");
    }
    return 0;
}`,
  pascal: `program PercorreMatriz;
{$mode objfpc}{$R+}

var
  matriz: array[1..3, 1..4] of Integer;
  linha, coluna: Integer;

begin
  for linha := 1 to 3 do
  begin
    for coluna := 1 to 4 do
    begin
      matriz[linha, coluna] := (linha - 1) * 4 + coluna;
      write(matriz[linha, coluna], ' ');
    end;
    writeln;
  end;
end.`
};
