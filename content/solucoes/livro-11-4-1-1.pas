program nomes_em_registros;
type TNota = record
       nota: Integer;
     end;
     TIntervalo = record
       primeiro,ultimo: Integer;
     end;
var nota: TNota;
    faixa: TIntervalo;

begin
  { 1. Falso: TNota tem um unico campo.
    2. Verdadeiro: cada campo de um mesmo record precisa de nome proprio.
       Se os dois campos de TIntervalo se chamassem primeiro,
       faixa.primeiro nao identificaria qual deles acessar.
    3. Falso: nota e nota.nota coexistem porque pertencem a escopos diferentes. }
  nota.nota := 7;
  faixa.primeiro := 2;
  faixa.ultimo := 9;
  writeln(nota.nota,' ',faixa.primeiro,' ',faixa.ultimo)
end.
