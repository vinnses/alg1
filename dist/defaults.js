"use strict";

const defaultPrograms = {
  c: `#include <stdio.h>

int main(void) {
    int matriz[3][4] = {
        {1,  2,  3,  4},
        {5,  6,  7,  8},
        {9, 10, 11, 12}
    };

    for (int linha = 0; linha < 3; linha++) {
        for (int coluna = 0; coluna < 4; coluna++) {
            printf("%d ", matriz[linha][coluna]);
        }
        printf("\\n");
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
