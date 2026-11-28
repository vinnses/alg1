program Prova2017;
const MAX = 6; { No enunciado: 200. Reduzido para a amostra. }
type tpMatriz = array[1..MAX, 1..MAX] of Integer;

var M: tpMatriz;
    N, linIni, colIni, tam, num: Integer;
    achei: Boolean;

procedure ler_matriz(var M: tpMatriz; N: Integer);
var i, j: Integer;
begin
    for i := 1 to N do
        for j := 1 to N do
            read(M[i, j])
end;

procedure imprimir_matriz(var M: tpMatriz; N: Integer);
var i, j: Integer;
begin
    for i := 1 to N do
    begin
        for j := 1 to N do
        begin
            if j > 1 then write(' ');
            write(M[i, j])
        end;
        writeln
    end
end;

function achar_borda_quadrada(var M: tpMatriz;
                              N, linIni, colIni, tam: Integer): Boolean;
var linFim, colFim, k, desloc: Integer;
    igual: Boolean;
begin
    achar_borda_quadrada := false;
    if (tam >= 2) and (tam <= N) and
       (linIni >= 1) and (linIni <= N - tam + 1) and
       (colIni >= 1) and (colIni <= N - tam + 1) then
    begin
        linFim := linIni + tam - 1;
        colFim := colIni + tam - 1;
        k := M[linIni, colIni];
        igual := true;
        desloc := 0;
        while (desloc < tam) and igual do
        begin
            igual := (M[linIni, colIni + desloc] = k) and
                     (M[linFim, colIni + desloc] = k) and
                     (M[linIni + desloc, colIni] = k) and
                     (M[linIni + desloc, colFim] = k);
            desloc := desloc + 1
        end;
        achar_borda_quadrada := igual
    end
end;

procedure remover_cor(var M: tpMatriz; N, num: Integer);
var i, j: Integer;
begin
    for i := 1 to N do
        for j := 1 to N do
            if M[i, j] = num then
                M[i, j] := 0
end;

begin
    read(N);
    if (N >= 1) and (N <= MAX) then
    begin
        ler_matriz(M, N);

        { a. Primeira borda com canto em [1,1]. }
        tam := 2;
        achei := false;
        while (tam <= N) and (not achei) do
        begin
            achei := achar_borda_quadrada(M, N, 1, 1, tam);
            tam := tam + 1
        end;
        if achei then
        begin
            num := M[1, 1];
            remover_cor(M, N, num)
        end;

        { b. Primeira borda 3 x 3 na matriz alterada. }
        linIni := 1;
        achei := false;
        while (linIni <= N - 2) and (not achei) do
        begin
            colIni := 1;
            while (colIni <= N - 2) and (not achei) do
            begin
                achei := achar_borda_quadrada(M, N, linIni, colIni, 3);
                if achei then
                begin
                    num := M[linIni + 1, colIni + 1];
                    remover_cor(M, N, num)
                end;
                colIni := colIni + 1
            end;
            linIni := linIni + 1
        end;
        imprimir_matriz(M, N)
    end
end.
