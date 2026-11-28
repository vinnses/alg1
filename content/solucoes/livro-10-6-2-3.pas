program maior_sequencia;
const Max = 16; { Limite de dimensao no simulador. }
type TMatriz = array[1..Max,1..Max] of Integer;
var m: TMatriz;
    n,c,l_ini,c_ini,l_fim,c_fim,maior: Integer;

procedure le_matriz(var a: TMatriz; linhas,colunas: Integer);
var i,j: Integer;
begin
  for i := 1 to linhas do
    for j := 1 to colunas do read(a[i,j])
end;

procedure procura(var a: TMatriz; linhas,colunas,dl,dc: Integer);
var i,j,l,f,t: Integer;
begin
  for i := 1 to linhas do
    for j := 1 to colunas do
    begin
      if (i-dl < 1) or (j-dc < 1) or (a[i-dl,j-dc] <> a[i,j]) then
      begin
        l := i; f := j; t := 1;
        while (l+dl <= linhas) and (f+dc <= colunas) and
              (a[l+dl,f+dc] = a[i,j]) do
        begin
          l := l + dl; f := f + dc; t := t + 1
        end;
        if t > maior then
        begin
          maior := t;
          l_ini := i; c_ini := j;
          l_fim := l; c_fim := f
        end
      end
    end
end;

begin
  read(n,c);
  if (n < 1) or (c < 1) or (n > Max) or (c > Max) then exit;
  le_matriz(m,n,c);
  maior := 0;
  procura(m,n,c,0,1);
  procura(m,n,c,1,0);
  writeln(l_ini,' ',c_ini);
  writeln(l_fim,' ',c_fim)
end.
