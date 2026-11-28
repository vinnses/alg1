"use strict";

const defaultProgram = "program PercorreMatriz;\n\nvar\n  matriz: array[1..3, 1..4] of Integer;\n  linha, coluna: Integer;\n\nbegin\n  for linha := 1 to 3 do\n  begin\n    for coluna := 1 to 4 do\n    begin\n      matriz[linha, coluna] := (linha - 1) * 4 + coluna;\n      write(matriz[linha, coluna], ' ');\n    end;\n    writeln;\n  end;\nend.";

const examples = {
  "matrix": {
    "label": "Soma de uma matriz",
    "expected": "Soma: 27\n",
    "pascalInput": "3 1 0 2\n4 2 1 0\n0 5 3 1\n2 0 1 2",
    "pascal": "program SomaMatriz;\n{$mode objfpc}{$R+}\n\nvar\n  matriz: array[1..4, 1..4] of Integer;\n  linha, coluna, soma: Integer;\n\nbegin\n  for linha := 1 to 4 do\n    for coluna := 1 to 4 do\n      read(matriz[linha, coluna]);\n\n  soma := 0;\n  for linha := 1 to 4 do\n    for coluna := 1 to 4 do\n      soma := soma + matriz[linha, coluna];\n\n  writeln('Soma: ', soma);\nend."
  },
  "vector": {
    "label": "Maior valor de um vetor",
    "input": "3 1 9 2 7",
    "expected": "Maior: 9\n",
    "pascal": "program MaiorVetor;\n{$mode objfpc}{$R+}\n\nconst N = 5;\ntype TVetor = array[1..N] of Integer;\nvar vetor: TVetor;\n    i: Integer;\n\nfunction Maior(var valores: TVetor): Integer;\nvar\n  posicao, resposta: Integer;\nbegin\n  resposta := valores[1];\n  for posicao := 2 to N do\n    if valores[posicao] > resposta then\n      resposta := valores[posicao];\n  Maior := resposta;\nend;\n\nbegin\n  for i := 1 to N do\n    read(vetor[i]);\n  writeln('Maior: ', Maior(vetor));\nend."
  },
  "bounds": {
    "label": "Índice fora dos limites",
    "input": "5 8 3",
    "expected": "16\n",
    "pascal": "program LimiteDoVetor;\n{$mode objfpc}{$R+}\n\nvar\n  vetor: array[1..3] of Integer;\n  i, soma: Integer;\n\nbegin\n  for i := 1 to 3 do\n    read(vetor[i]);\n\n  soma := 0;\n  for i := 1 to 4 do\n    soma := soma + vetor[i];\n\n  writeln(soma);\nend."
  },
  "square": {
    "label": "Maior submatriz de uns",
    "input": "0 1 0 1 1 1\n0 1 1 1 1 0\n0 1 1 1 0 1\n1 1 1 1 0 1\n0 0 1 0 1 0\n0 1 0 1 0 1",
    "expected": "(2,2) (4,4)\n",
    "pascal": "program MaiorSubmatriz;\n{$mode objfpc}{$R+}\n\nconst N = 6;\ntype TMatriz = array[1..N, 1..N] of Integer;\nvar\n  matriz: TMatriz;\n  i, j, lado, melhor, topo, esquerda: Integer;\n  encontrou: Boolean;\n\nfunction Valida(var dados: TMatriz; inicioI, inicioJ, tamanho: Integer): Boolean;\nvar r, c: Integer;\nbegin\n  for r := inicioI to inicioI + tamanho - 1 do\n    for c := inicioJ to inicioJ + tamanho - 1 do\n      if dados[r, c] = 0 then\n        exit(False);\n  Valida := True;\nend;\n\nbegin\n  for i := 1 to N do\n    for j := 1 to N do\n      read(matriz[i, j]);\n\n  melhor := 0;\n  for lado := 1 to N do\n  begin\n    encontrou := False;\n    for i := 1 to N - lado + 1 do\n      for j := 1 to N - lado + 1 do\n        if Valida(matriz, i, j, lado) and (lado > melhor) then\n        begin\n          melhor := lado;\n          topo := i;\n          esquerda := j;\n          encontrou := True;\n        end;\n    if not encontrou then\n      break;\n  end;\n  if melhor > 0 then\n    writeln('(', topo, ',', esquerda, ') (',\n            topo + melhor - 1, ',', esquerda + melhor - 1, ')');\nend."
  }
};
