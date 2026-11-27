"use strict";

const defaultPrograms = {
  c: `#include <stdio.h>
#define N 10

int quadrado_de_uns(int matriz[][N], int topo, int esquerda, int lado) {
    for (int linha = topo; linha < topo + lado; linha++) {
        for (int coluna = esquerda; coluna < esquerda + lado; coluna++) {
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

    // O primeiro quadrado válido é o maior.
    for (int lado = N; lado >= 1; lado--) {
        for (int topo = 0; topo <= N - lado; topo++) {
            for (int esquerda = 0; esquerda <= N - lado; esquerda++) {
                if (quadrado_de_uns(matriz, topo, esquerda, lado)) {
                    // O enunciado numera linhas e colunas a partir de 1.
                    printf("(%d,%d) (%d,%d)\\n",
                           topo + 1, esquerda + 1,
                           topo + lado, esquerda + lado);
                    return 0;
                }
            }
        }
    }
    printf("A matriz não contém 1.\\n");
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
