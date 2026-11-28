from pathlib import Path
import json, re, sys

dest = Path(sys.argv[1])
dest.mkdir(parents=True, exist_ok=True)
data = json.loads(Path(sys.argv[2]).read_text(encoding='utf-8'))
byfigure = {e['figura']: e for e in data if e['figura']}
demos = {}
authors = ['Marcos Alexandre Castilho', 'Fabiano Silva', 'Daniel Weingaertner']
official = 'https://www.inf.ufpr.br/marcos/livro_alg1/livro_alg1.pdf'
license_url = 'https://creativecommons.org/licenses/by-nc-nd/2.5/br/'
ten = '8.5 2 11 4.25 1 9 3 6 5 7\n'
mat_values = '  a[1,1] := 1; a[1,2] := 4; a[1,3] := 2;\n  a[2,1] := 6; a[2,2] := 3; a[2,3] := 8;\n'
vec_init = '  v[1] := 7.5; v[2] := 2; v[3] := 9; v[4] := 4.25;\n'
vec_order = '  v[1] := 2; v[2] := 4.25; v[3] := 7.5; v[4] := 9;\n'
mat_type = 'type matriz = array[0..8, 0..8] of Integer;\n'
reparos = {
 '10.4': [('w[j ,n]', 'w[n, i]')],
 '9.19': [('maior do que x )','maior do que x *)')],
 '12.23': [('intereseccao:=','interseccao:=')],
 '12.3': [('inserir_do_conjunto','inserir_no_conjunto')],
 '9.24': [('end\n       for l:=', 'end;\n       for l:=')],
 '12.22': [('(c1, c2: conjunto) conjunto;', '(c1, c2: conjunto): conjunto;')],
 '11.3': [('var tam_v: integer);\nbegin', 'var tam_v: integer);\nvar i: Integer;\nbegin')],
}
support = {
 'par': '''function eh_par(n: Integer): Boolean;
begin
  eh_par := n mod 2 = 0
end;
''',
 'zero': '''procedure zerar_vetor_i(var v: vetor_i; n: Integer);
var i: Integer;
begin
  for i := 1 to n do v[i] := 0
end;
''',
 'mdc': '''function mdc(a,b: Int64): Int64;
var resto: Int64;
begin
  while b <> 0 do
  begin
    resto := a mod b;
    a := b;
    b := resto
  end;
  mdc := a
end;
''',
 'conhece': '''function conhece(a,b: LongInt; m: matriz; n: LongInt): Boolean;
begin conhece := m[a,b] <> 0 end;
''',
 'minas': '''function ganhou(c: campo_minado): Boolean;
begin ganhou := c.status = VITORIA end;
function perdeu(c: campo_minado): Boolean;
begin perdeu := c.status = DERROTA end;
''',
 'pilha_minas': '''procedure inicializar_pilha(var p: pilha);
begin p.ini := 0 end;
function pilha_vazia(p: pilha): Boolean;
begin pilha_vazia := p.ini = 0 end;
procedure empilhar(e: coordenada; var p: pilha);
begin p.ini := p.ini + 1; p.v[p.ini] := e end;
function desempilhar(var p: pilha): coordenada;
begin desempilhar := p.v[p.ini]; p.ini := p.ini - 1 end;
''',
 'pilha_inunda': '''procedure inicializa_pilha(var p: pilha);
begin p.ini := 0 end;
function pilha_vazia(p: pilha): Boolean;
begin pilha_vazia := p.ini = 0 end;
procedure empilha(e: elemento; var p: pilha);
begin p.ini := p.ini + 1; p.v[p.ini] := e end;
function desempilha(var p: pilha): elemento;
begin desempilha := p.v[p.ini]; p.ini := p.ini - 1 end;
''',
}
sources = {}
for figure,e in byfigure.items():
    code = e['source'].strip()+'\n'
    for old,new in reparos.get(figure,[]): code=code.replace(old,new)
    sources[figure]=code

def programs(fig, input=''):
    demos[fig]={'code':sources[fig], 'input':input, 'changes':[]}
def demo(fig, types, variables, body, deps=(), input='', prefix='', changes=(), own=None):
    code = 'program Exemplo_' + fig.replace('.', '_').replace('-', '_') + ';\n{$mode objfpc}{$R+}\n'
    if prefix: code+=prefix.rstrip()+'\n'
    code += types.strip()+'\n' if types.strip() else ''
    code += ('var '+variables.strip()+'\n') if variables.strip() else ''
    code += '\n'.join(sources[dep] if dep in sources else support[dep] for dep in deps)
    code += own if own is not None else sources[fig]
    code += '\nbegin\n'+body.rstrip().rstrip(';')+'\nend.\n'
    notes = ['O programa chamador e os dados de teste foram preparados para o laboratório.']
    if reparos.get(fig): notes.append('A demonstração inclui ajustes para execução. O trecho do livro permanece disponível separadamente.')
    if fig == '10.4':
        notes.append('A última linha de cada coluna é acessada por w[n, i], sem usar o contador após o for.')
    demos[fig]={'code':code, 'input':input,'changes':notes+list(changes)}

for f in ['9.1','9.4','9.5','9.6','9.7']: programs(f,ten)
programs('9.9','6\n8.5 2 11 4.25 1 9\n')
programs('9.11','5\n8.5 2 11 4.25 1\n')
programs('9.13'); programs('10.1',' '.join(str((k*7)%31) for k in range(500))+'\n'); programs('10.13')
for f, setup in {'9.13': '  v[1]:=2; v[10]:=8;', '10.13': '  w[1,1]:=2; w[10,10]:=8;'}.items():
    demos[f]['code'] = sources[f].replace('begin\n', 'begin\n'+setup+'\n', 1)
    demos[f]['changes'] = ['Dois elementos da origem foram preenchidos para tornar a cópia visível no teste de mesa.']
for f in ['9.2','9.3']:
    demos[f]={'code':'program LeituraVetor;\nvar v: array[1..200] of Real; i: Integer;\n'+sources[f], 'input':ten, 'changes':['As declarações foram incluídas para executar o bloco do livro.']}
demo('9.8','type vetor = array[1..200] of Real;', 'v: vetor; i: Integer;', '  for i := 1 to 10 do read(v[i]);\n  imprimir_ao_contrario(v); writeln', input=ten)
demo('9.10','type vetor_i = array[0..10] of Integer;', 'v: vetor_i; i: Integer;', '  for i := 1 to 6 do read(v[i]);\n  imprimir_pares(v, 6)', ('par',), '15 12 27 23 7 2\n')
for f in ['9.12','9.15','9.16','9.17','9.18','9.19','9.21','9.22','9.23','9.24','9.25','9.26']:
    name=byfigure[f]['rotinas'][0][1]
    ordered=f in ['9.19','9.21','9.22','9.23','9.24']
    init=vec_order if ordered else vec_init
    if f=='9.12': body='  writeln('+name+'(v, 4):0:2)'
    elif f=='9.15': body='  w[1]:=1; w[2]:=2; w[3]:=3; w[4]:=4;\n  writeln(prod_escalar(v,w,4):0:2)'
    elif f in ['9.16','9.17','9.18','9.19','9.21']: body=f'  writeln({name}(4.25, v, 4))'
    elif f=='9.22': body='  n:=4; remove_vetor_ordenado(2,v,n);\n  for i:=1 to n do writeln(v[i]:0:2)'
    elif f=='9.23': body='  n:=4; insere_vetor_ordenado(3.5,v,n);\n  for i:=1 to n do writeln(v[i]:0:2)'
    elif f=='9.24': body='  w[1]:=3; w[2]:=6; merge_vetores(v,4,w,2,r);\n  for i:=1 to 6 do writeln(r[i]:0:2)'
    else: body=f'  {name}(v,4); for i:=1 to 4 do writeln(v[i]:0:2)'
    demo(f,'type vetor_r = array[0..50] of Real;', 'v,w,r: vetor_r; n,i: Integer;',init+body)
demo('9.14','type vetor_i = array[0..10] of Integer;', 'v,w,r: vetor_i; i: Integer;', '  for i:=1 to 3 do begin v[i]:=i; w[i]:=2*i end;\n  somar_vetores(v,w,r,3);\n  for i:=1 to 3 do writeln(r[i])')
for f in ['9.27','9.28','9.29','9.30','9.31','9.32','9.33']:
    deps={'9.28':('zero',),'9.29':('zero','9.28'),'9.33':('mdc',)}.get(f,())
    name=byfigure[f]['rotinas'][0][1]
    body= f'  {name}(v,4); for i:=1 to 4 do writeln(v[i])' if f in ('9.29','9.30','9.31','9.32') else f'  v[1]:=2; v[2]:=3; v[3]:=1;\n  writeln({name}(v,3))'
    demo(f,'type vetor_i = array[0..10] of Integer;', 'v: vetor_i; i: Integer;',body,deps)
for f,body in {'9.34':'writeln(valor_no_ponto(p,2,2):0:2)','9.35':'derivar(p,2,r,g); writeln(g); writeln(r[1]:0:2)','9.36':'writeln(valor_derivada_no_ponto(p,2,2):0:2)','9.37':'somar(p,2,q,1,r,g); writeln(g); writeln(r[1]:0:2)','9.38':'multiplicar(p,2,q,1,r,g); writeln(g); writeln(r[3]:0:2)'}.items():
    demo(f,'type polinomio = array[0..20] of Real;', 'p,q,r: polinomio; g: Integer;', '  p[0]:=1; p[1]:=-2; p[2]:=3; q[0]:=2; q[1]:=1;\n  '+body)

matrix_calls={
 '10.2':'ler_matriz(a,n,m); writeln(a[1,1])',
 '10.3':'imprimir_matriz(a,2,3)',
 '10.4':'imprimir_transposta(a,2,3)',
 '10.5':'imprimir_uma_linha(a,2,3,1)',
 '10.6':'imprimir_uma_coluna(a,2,3,2)',
 '10.7':'imprimir_os_pares(a,2,3)',
 '10.8':'imprimir_as_linhas_e_colunas_pares(a,2,3)',
 '10.9':'writeln(acha_menor_matriz(a,2,3))',
 '10.10':'b:=a; somar_matrizes(a,b,r,2,3); writeln(r[2,3])',
 '10.12':'b[1,1]:=1; b[2,1]:=2; b[3,1]:=3; multiplicar_matrizes(a,2,3,b,3,1,r,n,m); writeln(r[1,1])',
 '10.14':'writeln(busca(a,2,3,4))',
 '10.15':'a[2,3]:=4; writeln(tem_repetidos(a,2,3))',
 '10.16':'n:=2; m:=3; v[1]:=11; v[2]:=12; inserir_coluna_no_fim(a,v,n,m); writeln(a[2,m])',
 '10.17':'n:=2; m:=3; v[1]:=11; v[2]:=12; insere_coluna_k(a,v,n,m,2); writeln(a[2,2])'
}
for f,call in matrix_calls.items():
    demo(f,mat_type+'type vetor_i = array[0..10] of Integer;', 'a,b,r: matriz; v: vetor_i; n,m: Integer;',
         ('' if f=='10.2' else mat_values)+'  '+call, ('par',) if f in ('10.7','10.8') else (),
         '2 3\n1 4 2\n6 3 8\n' if f=='10.2' else '',
         changes=('A declaração da matriz foi dimensionada para a demonstração.',))
demo('10.11',mat_type,'a,b: matriz;',
     '  a[1,1]:=2; a[1,2]:=3; b[1,1]:=4; b[2,1]:=5;\n  writeln(prod_escalar(1,1,2))',
     own='function prod_escalar(i,j,m: Integer): Integer;\nvar soma,k: Integer;\n'+sources['10.11'])
for f,call in {'10.19':'ler_pgm(a,l,c,m); writeln(a[1,1])','10.20':'imprimir_pgm(a,2,3,10)','10.22':'clarear_pgm(a,2,3,8,3); writeln(a[2,3])','10.25':'zoom_pgm(a,2,2,b,l,c,m); writeln(b[1,1])','10.26':'writeln(media_4_vizinhos(a,1,1))','10.27':'writeln(maior_valor(a,2,3))','10.29':'detectar_bordas_pgm(a,b,3,3,m); writeln(b[2,2])'}.items():
    demo(f,'const limiar=12;\ntype imagem = array[1..8, 1..8] of Integer;','a,b: imagem; l,c,m: Integer;',mat_values+'  '+call,('10.26','10.27') if f=='10.25' else (), 'P2\n3 2\n10\n1 4 2\n6 3 8\n' if f=='10.19' else '',changes=('A imagem da demonstração usa dimensões reduzidas.',))

byfigure['11.1'] = {'pagina':272,'paginaPdf':283,'secao':'11.1','figura':'11.1','titulo':'Imprimindo registros',
 'source':'''procedure imprime_reg (r : cliente);
begin
     with r do
     begin
          writeln (nome);
          writeln (fone);
          writeln (endereco);
          writeln (idade);
          writeln (rg);
          writeln (cpf);
     end;
end;
''','rotinas':[('procedure','imprime_reg')]}
data.append(byfigure['11.1'])
sources['11.1']=byfigure['11.1']['source']

cliente='''type cliente = record
  nome: string[50]; fone: LongInt; endereco: string;
  idade: Integer; rg: LongInt; cpf: QWord;
end;
bd = array[1..8] of cliente;
'''
client_init="""  banco[1].nome:='Ana'; banco[1].fone:=2021; banco[1].cpf:=40;
  banco[2].nome:='Luiz'; banco[2].fone:=2078; banco[2].cpf:=20;
"""
for f, call in {'11.1':'imprime_reg(banco[1])','11.3':'carregar_todos_clientes(banco,n); writeln(banco[1].nome)','11.4':'busca_telefone(banco,2,20)','11.5':'ordena_por_cpf(banco,2); writeln(banco[1].cpf)','11.6':'troca(banco,1,2); writeln(banco[1].nome)'}.items():
    demo(f,cliente,'banco: bd; n: Integer;',client_init+'  '+call,('11.6',) if f=='11.5' else (), '1\nAna\n2021\nRua A\n20\n44\n40\n' if f=='11.3' else '', changes=('O banco da demonstração comporta oito clientes em vez de 10.000.',))
demo('11.2','type vetor = array[1..20] of Real;\ntipo_vetor = record tam: Integer; dados: vetor end;',
     'v: tipo_vetor;', '  ler_vetor(v); writeln(v.tam); writeln(v.dados[2]:0:2)',input='3\n8.6\n5.2\n2\n', changes=('O vetor da demonstração tem capacidade de 20 elementos em vez de 10.000.',))

sets='''type conjunto = record
  card, iterador: LongInt;
  v: array[0..102] of LongInt;
end;
matriz = array[0..8,0..8] of Integer;
'''
stack='''type pilha = record ini: LongInt; v: array[1..101] of LongInt end;
matriz = array[0..8,0..8] of Integer;
'''
ordered = {
 '12.2':('12.5','12.8','12.9','12.10'),
 '12.3':('12.5','12.8','12.9','12.10','12.20','12.7','conhece'),
 '12.4':('conhece',),
 '12.9':('12.8',),
 '12.10':('12.8','12.9'),
 '12.11':('12.8',),
 '12.13':('12.5',),
 '12.14':('12.5',),
 '12.15':('12.5',),
 '12.17':('12.5',),
 '12.22':('12.5','12.21','12.26'),
 '12.23':('12.5','12.21','12.26'),
 '12.24':('12.5','12.21','12.26'),
 '12.25':('12.21',),
 '12.26':('12.21',),
 '12.28':('12.21','12.25')
}
set_calls={
 '12.2':'ler(a,3); writeln(a.card)', '12.3':'eliminar_nao_celebridade(a,m,3); writeln(a.card)',
 '12.4':'m[1,2]:=1; m[3,2]:=1; writeln(eh_celebridade(2,m,3))',
 '12.5':'inicializar_conjunto(a); writeln(a.card)', '12.6':'writeln(conjunto_vazio(a))',
 '12.7':'writeln(cardinalidade(a))','12.8':'writeln(busca_binaria(4,a))',
 '12.9':'writeln(pertence(4,a))', '12.10':'inserir_no_conjunto(3,a); writeln(a.card); writeln(a.v[2])',
 '12.11':'remover_do_conjunto(4,a); writeln(a.card)', '12.12':'writeln(sao_iguais(a,b))',
 '12.13':'r:=uniao(a,b); writeln(r.card)', '12.14':'r:=interseccao(a,b); writeln(r.card)',
 '12.15':'r:=diferenca(a,b); writeln(r.card)', '12.16':'writeln(contido(a,b))',
 '12.17':'r:=copiar_conjunto(a); writeln(r.v[2])','12.18':'a.iterador:=1; if incrementar_iterador(a,x) then writeln(x)',
 '12.19':'iniciar_iterador(a); writeln(a.iterador)', '12.20':'writeln(retirar_um_elemento(a)); writeln(a.card)',
 '12.21':'writeln(pertence(4,a))', '12.22':'r:=uniao(a,b); writeln(r.card)',
 '12.23':'r:=interseccao(a,b); writeln(r.card)', '12.24':'r:=diferenca(a,b); writeln(r.card)',
 '12.25':'writeln(contido(a,b))','12.26':'inserir_no_conjunto(3,a); writeln(a.card)',
 '12.27':'remover_conjunto(4,a); writeln(a.card)','12.28':'writeln(sao_iguais(a,b))'
}
set_setup='  a.card:=2; a.v[1]:=2; a.v[2]:=4; b.card:=2; b.v[1]:=4; b.v[2]:=7;\n'
for f,call in set_calls.items():
    demo(f,sets,'a: conjunto; b,r: conjunto; m: matriz; x: LongInt;',set_setup+'  '+call,ordered.get(f,()),'7 4 2\n' if f=='12.2' else '')
for f,call in {'12.30':'eliminar_nao_celebridade(p,m,2); writeln(p.v[p.ini])','12.31':'inicializar_pilha(p); writeln(p.ini)','12.32':'writeln(pilha_vazia(p))','12.33':'writeln(pilha_unitaria(p))','12.34':'empilhar(12,p); writeln(p.v[p.ini])','12.35':'writeln(desempilhar(p)); writeln(p.ini)','12.36':'writeln(topo(p))'}.items():
    demo(f,stack,'p: pilha; m: matriz;', '  p.ini:=2; p.v[1]:=1; p.v[2]:=2; m[1,2]:=1;\n  '+call,
         ('12.33','12.34','12.35','conhece') if f=='12.30' else ())
def complete_program(f, definitions, deps, input, fixes=(), note=None):
    code=sources[f]
    for old,new in fixes: code=code.replace(old,new)
    first,rest=code.split('\n',1)
    index=next((m.start() for m in re.finditer(r'^begin\b',rest,re.M)),None)
    if index is None: raise RuntimeError(f)
    routines='\n'.join(sources[d] if d in sources else support[d] for d in deps)
    demos[f]={'code':first+'\n{$mode objfpc}{$R+}\n'+definitions+'\n'+rest[:index]+routines+rest[index:],
              'input':input,'changes':[note or 'Foram acrescentadas as declarações e rotinas de apoio para executar o programa.']}
complete_program('12.1',sets,('12.5','12.7','12.8','12.9','12.10','12.14','12.2'),'1 2 3 4 5 6\n1\n6 1 2 3 4 5 6\n',
                 (('n, num_acertos: longint;','i, tam_aposta, n, num_acertos: longint;'),),
                 'Foram acrescentadas as rotinas do conjunto e duas declarações ausentes no quadro.')
complete_program('12.29',stack,('12.31','12.32','12.34','12.35'),'1 2 -2 -1 0\n',
                 (("nao eh bem formada')\nend;\n", "nao eh bem formada')\nend.\n"),), 'Foram acrescentadas as rotinas da pilha e a pontuação final do programa.')

mines_defs='''const MAX=3; { No livro: 9. Reduzido para a amostra. }
MINA=-1; NADA=0; BORDA=-2; VITORIA=1; DERROTA=2; EM_ANDAMENTO=3;
SIMBOLO_MINA='@ '; SIMBOLO_SEM_MINA_VIZ=' '; SIMBOLO_ESCONDIDO='* ';
type quadrado = record info: LongInt; revelado: Boolean end;
matriz = array[0..MAX+1,0..MAX+1] of quadrado;
campo_minado = record
  x,y,total_minas,falta_abrir,status: LongInt;
  m: matriz
end;
coordenada = record x,y: LongInt end;
pilha = record ini: LongInt; v: array[1..128] of coordenada end;
'''
mines_init='  c.x:=3; c.y:=3; c.total_minas:=1; c.falta_abrir:=8; c.m[2,2].info:=MINA;\n'
mines_calls={
 '13.5':('inicializar_campo(c); writeln(c.total_minas)',('13.7','13.6','13.8','13.10','13.9'),'3\n3\n1\n'),
 '13.6':('zerar_campo(c); writeln(c.m[2,2].info)',('13.7',),''),
 '13.7':('writeln(eh_borda(0,1,c)); writeln(eh_borda(2,2,c))',(), ''),
 '13.8':('c.m[2,2].info:=0; gerar_minas(c); writeln(c.total_minas)',(), ''),
 '13.9':('contar_vizinhos_com_mina(c); writeln(c.m[1,1].info)',('13.10',),''),
 '13.10':('writeln(num_vizinhos_com_mina(1,1,c))',(),''),
 '13.11':('ler_jogada(x,y,c); writeln(x); writeln(y)',(),'1\n2\n'),
 '13.13':('imprimir_campo(c)',(),''),
 '13.14':('executar_jogada(2,2,c); writeln(c.status)',('pilha_minas','13.7','13.15','13.16'),''),
 '13.15':('revelar_tudo(c); writeln(c.m[2,2].revelado)',(),''),
 '13.16':('inicializar_pilha(p); e.x:=1; e.y:=1; empilhar(e,p); writeln(abrir_vizinhos_sem_mina(c,p))',('pilha_minas','13.7'),'')
}
for f,(call,deps,inp) in mines_calls.items():
    demo(f,mines_defs,'c: campo_minado; p: pilha; e: coordenada; x,y: LongInt;',mines_init+'  '+call,deps,inp,prefix='uses CRT;' if f=='13.13' else '',changes=('A declaração compartilhada corresponde à fase de uso da rotina.',))
complete_program('13.1','uses CRT;\n'+mines_defs,
                 ('pilha_minas','13.7','13.6','13.8','13.10','13.9','13.5','13.13','13.11','13.15','13.16','13.14','minas'),
                 '1\n1\n1\n1\n1\n')

flood='''const MAX=2; { No livro: 30. Reduzido para a amostra. }
GANHOU=1; NAO_ACABOU=2; PERDEU=3;
type tipo_jogo = record
  matriz: array[0..MAX+1,0..MAX+1] of Integer;
  tam,num_jogadas,max_jogadas,num_cores,estado_jogo: Integer;
end;
elemento = record x,y: Integer end;
pilha = record ini: Integer; v: array[1..1024] of elemento end;
'''
flood_setup='  jogo.tam:=2; jogo.num_cores:=3; jogo.max_jogadas:=5; jogo.estado_jogo:=NAO_ACABOU;\n  jogo.matriz[1,1]:=1; jogo.matriz[1,2]:=1; jogo.matriz[2,1]:=2; jogo.matriz[2,2]:=3;\n'
for f,call in {'13.18':'ler_conf_tabuleiro(jogo); writeln(jogo.tam)','13.19':'iniciar_jogo(jogo); writeln(jogo.matriz[1,1])','13.20':'writeln(acabou(jogo))',
               '13.21':'jogo.estado_jogo:=GANHOU; writeln(ganhou(jogo))','13.22':'writeln(ler_cor(jogo))','13.23':'imprimir_jogo(jogo)',
               '13.24':'inunda(jogo,3); writeln(jogo.matriz[1,2])','13.25':'iniciar_jogo(jogo); writeln(jogo.matriz[0,0])',
               '13.26':'writeln(inunda_vizinho(jogo,1,3,1,2)); writeln(jogo.matriz[1,2])','13.27':'writeln(testa_vitoria(jogo))'}.items():
    definitions = flood if f == '13.24' else flood[:flood.index('elemento =')]
    demo(f,definitions,'jogo: tipo_jogo;',flood_setup+'  '+call,('pilha_inunda','13.26','13.27') if f=='13.24' else (),
        '3\n2\n5\n' if f=='13.18' else '2\n' if f=='13.22' else '',prefix='uses CRT;' if f=='13.23' else '',
        changes=('A demonstração usa a declaração com borda mostrada no refinamento da página 335.',))
complete_program('13.17','uses CRT;\n'+flood,
                 ('pilha_inunda','13.18','13.25','13.20','13.21','13.22','13.23','13.26','13.27','13.24'),
                 '3\n2\n5\n2\n3\n',
                 (('type tipo_jogo = (* TAD a ser definido depois *)\n         jogo: tipo_jogo; var','var jogo: tipo_jogo;'),
  ('escolhe_cor(jogo)','ler_cor(jogo)'), ('until not acabou','until acabou'),
  ('       repeat\n', '       jogo.matriz[1,1]:=1; jogo.matriz[1,2]:=1;\n       jogo.matriz[2,1]:=2; jogo.matriz[2,2]:=3;\n       repeat\n')),
                 'O quadro inicial apresenta lacunas. O demonstrador reúne os refinamentos posteriores e ajusta a declaração, a leitura e o critério de término, e fixa um tabuleiro de 2 × 2 para a sequência de estudo.')

for f in [key for key in demos if key.startswith("13.") and int(key.split(".")[1]) >= 17]:
    demos[f]["code"] = re.sub(r'(?<!\w)GANHOU(?!\w)', "ESTADO_GANHOU", demos[f]["code"])
    if f in ("13.17", "13.21"):
        demos[f]["changes"].append("A constante GANHOU recebeu outro nome na demonstração para evitar conflito com a função ganhou.")

outlined = {'9.2','9.3','10.11'}
ids = set()
all_entries = []
for e in sorted(data,key=lambda item:(item['pagina'],float(item['figura'].split('.')[-1]) if item['figura'] else -1)):
    f = e['figura']
    if f not in demos or not (e['rotinas'] or f in outlined):
        continue
    alias=f or 'pagina-'+str(e['pagina'])
    if alias in ids:
        alias+='-2'
    ids.add(alias)
    id='figura-'+alias.replace('.','-') if f else alias
    kinds = list(dict.fromkeys(k for k,_ in e['rotinas']))
    title=e['titulo'] or ', '.join(n for _,n in e['rotinas'][:3])
    d=demos[f]
    if f == '12.25':
        title = 'Verifica se um conjunto está contido em outro com vetores não ordenados'
    citation = ('// Algoritmos e Estruturas de Dados I — ' + ', '.join(authors)
                + '\n// Seção ' + e['secao'] + ', p. ' + str(e['pagina'])
                + (', figura ' + f if f else '') + '. CC BY-NC-ND 2.5 Brasil.\n'
                + '// ' + official + '#page=' + str(e['paginaPdf']) + '\n'
                + '// ' + license_url + '\n')
    demonstration = citation + d['code'] if d.get('code') else None
    entry={'id':id,'capitulo':int(e['secao'].split('.')[0]),'secao':e['secao'],'pagina':e['pagina'],
           'paginaPdf':e['paginaPdf'],'figura':f,'titulo':title,'tipos':kinds or ['fragmento'],
           'nomes':[n for _,n in e['rotinas']], 'fonte': e['source'],
           'demo':demonstration,'integral':bool(d.get('code') and d['code'].strip() == e['source'].strip()),'entrada':d.get('input',''),'notas':d.get('changes',[]),
           'observacao':d.get('note') or (None if d.get('code') else 'Trecho de referência. O livro apresenta a declaração ou estrutura para ler junto com as implementações da seção.')}
    (dest/(id+'.json')).write_text(json.dumps(entry,ensure_ascii=False,indent=2)+'\n')
    all_entries.append(entry)
(dest.parent/'livro.json').write_text(json.dumps({'titulo':'Algoritmos e Estruturas de Dados I','edicao':'1.0.3','autores':authors,'pdf':official,'licenca':license_url,'exemplos':[{k:e[k] for k in ['id','capitulo','secao','pagina','figura','titulo','tipos','nomes']} for e in all_entries]},ensure_ascii=False,indent=2)+'\n')
print(len(all_entries),'exemplos;',sum(e['demo'] is not None for e in all_entries),'demos')
