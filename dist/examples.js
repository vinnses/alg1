"use strict";

const referenceMatrix = `0 1 0 1 1 1
0 1 1 1 1 0
0 1 1 1 0 1
1 1 1 1 0 1
0 0 1 0 1 0
0 1 0 1 0 1`;

const examples = {
  matrix: {
    label: "Soma de uma matriz",
    expected: "Soma: 27\n",
    c: `#include <stdio.h>

int main(void) {
    int matriz[4][4] = {
        {3, 1, 0, 2},
        {4, 2, 1, 0},
        {0, 5, 3, 1},
        {2, 0, 1, 2}
    };
    int soma = 0;

    for (int linha = 0; linha < 4; linha++) {
        for (int coluna = 0; coluna < 4; coluna++) {
            soma += matriz[linha][coluna];
        }
    }
    printf("Soma: %d\\n", soma);
    return 0;
}`,
    pascalInput: "3 1 0 2\n4 2 1 0\n0 5 3 1\n2 0 1 2",
    pascal: `program SomaMatriz;
{$mode objfpc}{$R+}

var
  matriz: array[1..4, 1..4] of Integer;
  linha, coluna, soma: Integer;

begin
  for linha := 1 to 4 do
    for coluna := 1 to 4 do
      read(matriz[linha, coluna]);

  soma := 0;
  for linha := 1 to 4 do
    for coluna := 1 to 4 do
      soma := soma + matriz[linha, coluna];

  writeln('Soma: ', soma);
end.`
  },
  vector: {
    label: "Maior valor de um vetor",
    input: "3 1 9 2 7",
    expected: "Maior: 9\n",
    c: `#include <stdio.h>
#define N 5

int maior(int vetor[], int tamanho) {
    int resposta = vetor[0];
    for (int i = 1; i < tamanho; i++) {
        if (vetor[i] > resposta) {
            resposta = vetor[i];
        }
    }
    return resposta;
}

int main(void) {
    int vetor[N];
    for (int i = 0; i < N; i++) {
        scanf("%d", &vetor[i]);
    }
    printf("Maior: %d\\n", maior(vetor, N));
    return 0;
}`,
    pascal: `program MaiorVetor;
{$mode objfpc}{$R+}

const N = 5;
type TVetor = array[1..N] of Integer;
var vetor: TVetor;
    i: Integer;

function Maior(var valores: TVetor): Integer;
var
  posicao, resposta: Integer;
begin
  resposta := valores[1];
  for posicao := 2 to N do
    if valores[posicao] > resposta then
      resposta := valores[posicao];
  Maior := resposta;
end;

begin
  for i := 1 to N do
    read(vetor[i]);
  writeln('Maior: ', Maior(vetor));
end.`
  },
  bounds: {
    label: "Índice fora dos limites",
    input: "5 8 3",
    expected: "16\n",
    c: `#include <stdio.h>

int main(void) {
    int vetor[3] = {5, 8, 3};
    int soma = 0;
    for (int i = 0; i <= 3; i++) {
        soma += vetor[i];
    }
    printf("%d\\n", soma);
    return 0;
}`,
    cInput: "",
    pascal: `program LimiteDoVetor;
{$mode objfpc}{$R+}

var
  vetor: array[1..3] of Integer;
  i, soma: Integer;

begin
  for i := 1 to 3 do
    read(vetor[i]);

  soma := 0;
  for i := 1 to 4 do
    soma := soma + vetor[i];

  writeln(soma);
end.`
  },
  square: {
    label: "Maior submatriz de uns",
    input: referenceMatrix,
    expected: "(2,2) (4,4)\n",
    c: `#include <stdio.h>
#define N 6

int valida(int matriz[][N], int i, int j, int lado) {
    for (int r = i; r < i + lado; r++) {
        for (int c = j; c < j + lado; c++) {
            if (matriz[r][c] == 0) return 0;
        }
    }
    return 1;
}

int main(void) {
    int matriz[N][N];
    int melhor = 0, topo = 0, esquerda = 0;
    for (int i = 0; i < N; i++) {
        for (int j = 0; j < N; j++) {
            scanf("%d", &matriz[i][j]);
        }
    }
    for (int lado = 1; lado <= N; lado++) {
        int encontrou = 0;
        for (int i = 0; i <= N - lado; i++) {
            for (int j = 0; j <= N - lado; j++) {
                if (valida(matriz, i, j, lado) && lado > melhor) {
                    melhor = lado;
                    topo = i;
                    esquerda = j;
                    encontrou = 1;
                }
            }
        }
        if (!encontrou) break;
    }
    if (melhor > 0) {
        printf("(%d,%d) (%d,%d)\\n", topo + 1, esquerda + 1,
               topo + melhor, esquerda + melhor);
    }
    return 0;
}`,
    pascal: `program MaiorSubmatriz;
{$mode objfpc}{$R+}

const N = 6;
type TMatriz = array[1..N, 1..N] of Integer;
var
  matriz: TMatriz;
  i, j, lado, melhor, topo, esquerda: Integer;
  encontrou: Boolean;

function Valida(var dados: TMatriz; inicioI, inicioJ, tamanho: Integer): Boolean;
var r, c: Integer;
begin
  for r := inicioI to inicioI + tamanho - 1 do
    for c := inicioJ to inicioJ + tamanho - 1 do
      if dados[r, c] = 0 then
        exit(False);
  Valida := True;
end;

begin
  for i := 1 to N do
    for j := 1 to N do
      read(matriz[i, j]);

  melhor := 0;
  for lado := 1 to N do
  begin
    encontrou := False;
    for i := 1 to N - lado + 1 do
      for j := 1 to N - lado + 1 do
        if Valida(matriz, i, j, lado) and (lado > melhor) then
        begin
          melhor := lado;
          topo := i;
          esquerda := j;
          encontrou := True;
        end;
    if not encontrou then
      break;
  end;
  if melhor > 0 then
    writeln('(', topo, ',', esquerda, ') (',
            topo + melhor - 1, ',', esquerda + melhor - 1, ')');
end.`
  }
};
