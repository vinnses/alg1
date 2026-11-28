#!/usr/bin/env python3
"""Build the study catalogue from the supplied book and original exam PDFs."""
import json
from math import comb
from pathlib import Path
import re
import shutil
import subprocess
import sys
import unicodedata

book, exam_dir, content = map(Path, sys.argv[1:4])
book_url = "https://www.inf.ufpr.br/marcos/livro_alg1/livro_alg1.pdf"
authors = "Marcos Alexandre Castilho, Fabiano Silva e Daniel Weingaertner"
index_name = "catalogo.json"
entries = []
shared_solutions = {
    "livro-10-6-5-7": "prova-2021-1-3",
    "prova-2010-2-3": "livro-10-6-7-1",
    "prova-2018-1-2-q1": "prova-2020-2-2-q1",
    "prova-2010-1-3": "livro-10-6-6-1",
    "prova-2008-2-3": "livro-11-4-5-1",
    "prova-2008-1-3-q1": "livro-10-6-5-4",
    "prova-2008-1-3-q2": "livro-10-6-5-5",
    "prova-2009-1-3-q1": "livro-10-6-4-2",
    "prova-2009-1-3-q2": "livro-10-6-4-3",
    "prova-2011-2-3-q1": "livro-10-6-4-2",
    "prova-2010-1-2-q1": "livro-9-10-4-6",
    "prova-2010-1-2-q2": "livro-9-10-4-7",
    "prova-2005-2-3": "livro-11-4-3-1",
    "prova-2005-1-3": "livro-13-3-3",
    "prova-2013-2-2-q2": "prova-2020-2-2-q2",
    "prova-2013-1-2-q2": "prova-2018-2-2-q1",
    "prova-2009-1-2-q3": "prova-2018-2-2-q2",
    "prova-2009-1-2-q4": "livro-9-10-7-1",
    "prova-2006-2-2-q2": "livro-9-10-4-5",
    "prova-2004-1-2-q3": "prova-2005-1-2-q5",
    "prova-2004-1-2-q4": "prova-2014-1-3",
    "prova-2003-2-2-q1": "prova-2004-2-2-q3",
    "prova-2003-1-2-q2": "prova-2005-1-2-q2",
    "prova-1995-1-2-q1": "prova-2003-1-2-q4",
    "prova-1995-1-2-q2": "livro-9-10-3-3",
    "prova-1995-1-2-q4": "livro-9-10-1-1",
    "prova-1995-1-3-q2": "prova-2002-2-3-q1",
    "prova-1995-1-3-q4": "prova-2003-2-2-q3",
    "prova-2004-2-3": "livro-13-3-2",
}
extra_cases = json.loads(Path(__file__).with_name("casos-adicionais.json").read_text())

def extract(pdf):
    text = subprocess.check_output(["pdftotext", "-layout", str(pdf), "-"], text=True)
    return unicodedata.normalize("NFC", text).replace("\N{SOFT HYPHEN}", "")

def write_json(path, data):
    path.write_text(json.dumps(data, indent=2, ensure_ascii=False) + "\n")

def register(data):
    id_ = data["id"]
    solution_id = shared_solutions.get(id_, id_)
    samples = extra_cases.get(solution_id)
    if samples:
        data["caso"] = samples[0]
    solution = Path("solucoes") / (solution_id + ".pas")
    if (content / solution).is_file():
        if data["caso"] is None:
            raise ValueError(f"Solução sem caso de teste: {id_}")
        data["solucao"] = solution.as_posix()
    else:
        data["solucao"] = None
    write_json(content / (id_ + ".json"), data)
    entries.append({key: data[key] for key in ("id", "modo", "titulo", "solucao", "questoes", "aviso") if key in data})

def make_entry(id_, mode, title, text, source, url, case=None):
    return {
        "id": id_,
        "modo": mode,
        "linguagem": "pascal",
        "titulo": title,
        "enunciado": text,
        "referencia": source,
        "fonteUrl": url,
        "caso": case,
    }

# These sample cases have explicit, unambiguous formats and independent expected values.
def sample(data, output):
    return {"entrada": data, "saida": output}

samples = {
    ("9.10.1", 2): sample("4 7 3 1 9 12 5 3 0\n", "4 7 3 1 9 12 5 3\n"),
    ("9.10.1", 3): sample("8\n4 7 3 1 9 12 5 3\n", "4 7 3 1 9 12 5 3\n"),
    ("9.10.5", 1): sample("6\n2 4 3 1 3 5\n2 4 3 1 3 5\n", "sim\n"),
    ("9.10.5", 2): sample("5 5\n2 2 0 3 4\n4 3 2 0 2\n", "sim\n"),
    ("10.6.1", 1): sample("2 3\n1 2 3\n4 5 6\n3 2\n1 4\n2 5\n3 6\n", "sim\n"),
    ("10.6.1", 2): sample("3\n0 1 0\n0 0 1\n1 0 0\n", "sim\n"),
    ("9.10.1", 4): sample("5\n", "3 4 9 8 15\n"),
    ("9.10.2", 1): sample("5\n", "-2 7 -2 7 -2\n"),
    ("9.10.2", 4): sample("7\n1 3 4 8 8 10 15\n", "sim\n"),
    ("9.10.2", 6): sample("7\n1 3 4 8 8 10 15\n4\n", "1 3 4 8 10 15\n"),
    ("9.10.2", 7): sample("1 8 8 8 8 10 15 0\n8\n", "2\n"),
    ("9.10.2", 8): sample("3 1 7 3 4 5 7 3 3 2\n", "3 7\n"),
    ("9.10.2", 10): sample("4\n2\n3 5\n", "-1\n"),
    ("9.10.3", 1): sample("8\n7 9 5 4 5 4 8 6\n", "3 2\n"),
    ("9.10.3", 2): sample("12\n5 2 -2 -7 3 14 10 -3 9 -6 4 1\n", "33.00\n"),
    ("9.10.4", 2): sample("", "\n".join(" ".join(str(comb(n, k)) for k in range(n+1)) for n in range(10)) + "\n"),
    ("10.6.1", 3): sample("2 2\n2.0 1.0\n4.0 3.0\n2 2\n1.5 -0.5\n-2 1\n", "sim\n"),
    ("10.6.2", 1): sample("4 4\n0 0 0 0\n1 0 2 2\n4 0 5 6\n0 0 0 0\n", "2 1\n"),
    ("10.6.2", 2): sample("2\n1 2\n2 1\n-3 0\n1 -2\n", "sim\n"),
    ("10.6.3", 1): sample("2 2\n0 1\n2 0\n", "3 2\n1 3\n"),
    ("10.6.3", 3): sample("3\n8 0 7\n4 5 6\n3 10 2\n", "sim\n"),
    ("10.6.5", 1): sample("5\n5 1 1996\n25 6 1965\n16 3 1951\n15 1 1996\n5 11 1965\n", "16 3 1951\n25 6 1965\n5 11 1965\n5 1 1996\n15 1 1996\n"),
}

book_sections = ("9.10", "10.6", "11.4", "12.3", "13.3")
lines = []
for page, block in enumerate(extract(book).split("\f"), 1):
    for line in block.splitlines():
        # Running heads have a page number at an edge and wide spacing.
        if re.match(r"^\s*\d+\s{5,}CAPÍTULO", line) or re.match(r"^\s*CAPÍTULO.*\s{5,}\d+\s*$", line):
            continue
        if re.match(r"^\s*\d+\.\d+\.\s+[A-ZÀ-Ü ]{4,}\s{5,}\d+\s*$", line):
            continue
        lines.append((page, line))

head = re.compile(r"^(\d+\.\d+(?:\.\d+)?)\s{2,}\S")
problem = re.compile(r"^ {1,3}(\d{1,2})\. (?=\S)")
section = None
current = None
counters = {}

def finish():
    if not current:
        return
    subsection, number, page, chunks = current
    if not len(" ".join(chunks).strip()) > 35:
        return
    id_ = "livro-" + subsection.replace(".", "-") + "-" + str(number)
    printed = page - 11
    title = f"Seção {subsection} · exercício {number}"
    text = "\n".join(chunks).strip()
    case = samples.get((subsection, number))
    register(make_entry(id_, "exercicios", title, text,
        f"Algoritmos e Estruturas de Dados I · {authors} · seção {subsection}, p. {printed}. CC BY-NC-ND 2.5 Brasil.",
        f"{book_url}#page={page}", case))

for page, line in lines:
    heading = head.match(line)
    if heading:
        finish()
        current = None
        code = heading[1]
        section = code if any(code == root or code.startswith(root + ".") for root in book_sections) and code != "13.3.1" else None
        continue
    if not section or "Referências Bibliográficas" in line or re.match(r"^Capítulo \d+", line):
        if current:
            finish()
            current = None
        section = None
        continue
    marker = problem.match(line)
    if marker and int(marker[1]) == counters.get(section, 0) + 1:
        finish()
        number = int(marker[1])
        counters[section] = number
        current = (section, number, page, [line.strip()])
    elif current:
        current[3].append(line.rstrip())
finish()

# Keep the original layout of the assessment PDFs available on demand.
archive = content / "provas"
archive.mkdir(exist_ok=True)
p3 = sample(
    "6\n2 2 3 4 5 6\n2 2 3 4 5 6\n1 1 1 4 5 6\n1 5 1 4 5 6\n1 1 1 4 5 6\n7 5 8 9 3 4\n",
    "0 0 3 4 0 6\n0 0 3 4 0 6\n1 1 1 4 0 6\n1 0 1 4 0 6\n1 1 1 4 0 6\n7 0 8 9 3 4\n",
)
p2021 = sample(
    "6\n0 1 0 1 1 1\n0 1 1 1 1 0\n0 1 1 1 0 1\n1 1 1 1 0 1\n0 0 1 0 1 0\n0 1 0 1 0 1\n",
    "(2,2) (4,4)\n",
)
exam_samples = {"2017.1.3": p3, "2021.1.3": p2021}
exam_questions = {
    "2025.1.2": [
        "Subsequência com a soma pedida",
        "Inteiro ausente",
    ],
    "2020.2.2": [
        "Remova uma quantidade de elementos consecutivos a partir de uma posição. Leia o vetor até zero e depois a quantidade e a posição. Se o trecho não couber no vetor, conserve-o.",
        "Leia dois vetores com seus tamanhos e insira todo o segundo no primeiro a partir da posição dada. O vetor resultante deve caber em 200 posições. Mostre o resultado ou indique que a operação é impossível.",
    ],
    "2019.1.3": [
        "Leia inteiros até zero. Use uma pilha para conferir se cada valor negativo fecha o último positivo ainda aberto, com o mesmo valor absoluto. Imprima SIM ou NAO.",
        "Calcule a maior soma de uma ampulheta de sete células em uma matriz quadrada. Cada ampulheta ocupa as três células do topo, a central e as três células da base de um bloco 3 × 3.",
    ],
    "2018.1.2": [
        "Implemente o procedimento remove(v, tam, pos, num), que remove um trecho de um vetor. Se o trecho não estiver inteiro no vetor, devolva o vetor inalterado. O programa chamador lê o vetor até zero e depois num e pos.",
        "Leia até 100 inteiros, terminando em zero, e imprima quantas vezes cada valor apareceu, na ordem de primeira ocorrência.",
    ],
    "2017.1.2": [
        "Particione um vetor em dois vetores, um com os valores menores que a média e outro com os demais. Calcule a média em uma função. O chamador lê o tamanho e os elementos do vetor.",
        "Conte quantas vezes um vetor x aparece de forma contígua dentro de y. Considere também as ocorrências sobrepostas. O chamador lê n, m, x e y.",
    ],
    "2019.2.3": [
        "Calcule a soma das células na interseção de dois retângulos da matriz. A entrada contém as dimensões, os elementos da matriz e, para cada retângulo, os cantos superior esquerdo e inferior direito.",
        "Leia duas listas de inteiros terminadas em zero e use o TAD Pilha para imprimir SIM se a segunda estiver exatamente na ordem inversa da primeira, ou NAO nos demais casos.",
    ],
    "2008.1.3": [
        "Simule o deslocamento das gotas pela janela até todas saírem. O programa lê as dimensões da janela, seguidas dos pares linha e coluna. O par (0, 0) encerra a entrada.",
        "Dobre a velocidade das gotas que começam na primeira linha. Quando uma gota rápida alcança uma lenta, mantenha somente a rápida. O programa recebe a mesma entrada da questão 1.",
    ],
    "2009.1.3": [
        "Leia uma imagem e um padrão no formato P2. Imprima as coordenadas coluna e linha de cada ocorrência. Ignore os pixels -1 do padrão.",
        "Gere uma imagem P2 em que cada ocorrência do padrão esteja cercada por uma borda fina com o valor máximo da imagem.",
    ],
    "2011.2.3": [
        "Leia uma imagem e um padrão no formato P2. Imprima as coordenadas coluna e linha de cada ocorrência. Ignore os pixels -1 do padrão.",
        "Gere uma imagem P2 em que cada retângulo correspondente a uma ocorrência do padrão esteja preenchido com zeros.",
    ],
    "2010.1.2": [
        "Simule dez instantes em uma rodovia de sete posições, sem ultrapassagens. Leia o tipo do veículo de cada instante e, se houver entrada, também a placa e a velocidade. Mostre o instante e a placa de cada veículo que sai.",
        "Acrescente uma pista de ultrapassagem. Um veículo pode usá-la se houver espaço, e volta à pista original depois de passar o veículo mais lento.",
    ],
    "2018.2.2": [
        "Verifique se uma sequência de tamanho par é balanceada. Após ordenar, confira se todas as somas dos pares de extremos são iguais.",
        "Preserve a primeira ocorrência de cada valor real e mova as demais ocorrências para o final, em ordem crescente. Leia o tamanho e os valores do vetor.",
        "Determine os valores impressos pelo programa da prova. O código demonstrativo usa duas casas decimais para os resultados reais.",
    ],
    "2015.2.2": [
        "Copie os elementos de um vetor que pertencem ao intervalo fechado de dois limites, preservando a ordem.",
        "Leia pares de inteiros positivos até (0,0). Para cada par, conte quantas divisões inteiras exatas sucessivas são possíveis pelo segundo número.",
    ],
    "2015.1.2": [
        "Cada valor positivo lido entra no conjunto de candidatos. Cada negativo pede um sorteio entre as posições já lidas. O zero termina a leitura.",
        "Preserve a primeira ocorrência de cada valor e mova as demais para o final, em ordem crescente. O zero termina a leitura.",
    ],
    "2013.2.2": [
        "Leia um vetor de inteiros positivos até zero e depois o limite. Acumule em ordem e imprima o elemento que faz cada nova soma ultrapassar o limite.",
        "Insira todos os elementos do segundo vetor no primeiro, a partir da posição escolhida, se o resultado couber.",
    ],
    "2013.1.2": [
        "Leia temperaturas em Fahrenheit até zero, converta para Celsius e calcule a média e o desvio padrão populacional.",
        "Verifique se uma sequência de tamanho par é balanceada. Após ordenar, confira se todas as somas dos pares de extremos são iguais.",
    ],
    "2009.1.2": [
        "Remova a posição p de um vetor de reais. No programa de demonstração, leia o tamanho e os elementos antes da posição.",
        "Insira um real em um vetor já ordenado, preservando a ordem.",
        "Preserve a primeira ocorrência de cada valor real e mova as demais para o final em ordem crescente.",
        "Leia 150 pares de crachá e número de apertos de mão. Conte quem cumprimentou pelo menos 120 pessoas.",
    ],
    "2005.2.2": [
        "Aplique as operações de inserção e remoção a um vetor de reais e mantenha a ordem crescente. O código 0 encerra a leitura.",
        "Conte as trocas da bolha e da seleção. Explique como os totais se generalizam para um vetor em ordem decrescente.",
        "Leia duas sequências de caracteres, cada uma terminada por ponto, e procure a primeira ocorrência da segunda na primeira.",
    ],
    "2006.1.2": [
        "Leia uma base, a quantidade de dígitos e os dígitos. Converta a representação para decimal ou escreva -1 se um dígito for inválido.",
        "Calcule a soma dos valores positivos dividida pela dos negativos. A leitura termina em zero.",
        "Leia dois vetores de reais até zero, ordene os dois e determine se um é permutação do outro.",
    ],
    "2007.2.3": [
        "Recupere até duas possíveis sequências binárias a partir da soma de cada dígito com seus vizinhos. Use -1 quando não houver solução para o primeiro dígito dado.",
        "Leia duas matrizes quadradas e teste se B é a soma de A com sua transposta.",
    ],
    "2007.1.2": [
        "Subtraia dois números binários de n bits representados por sinal e magnitude. Descarte os bits excedentes da magnitude.",
        "Leia reais até zero e o índice do pivô. Reorganize para que os valores menores venham antes do pivô e os demais depois.",
    ],
    "2006.2.3": [
        "Leia duas matrizes quadradas e verifique se seu produto é a identidade.",
        "Leia uma agenda de pessoas com nome, telefone e endereço e ordene pelo nome. A função compara deve distinguir menor, igual e maior.",
    ],
    "2006.2.2": [
        "Substitua a primeira ocorrência de uma palavra por outra num vetor de caracteres. Informe os três comprimentos na primeira linha e um texto por linha.",
        "Combine dois vetores dados dois pontos de corte. Cada resultado contém o prefixo de um vetor e o sufixo do outro.",
    ],
    "2007.2.2": [
        "Encontre a primeira ocorrência da palavra no texto a partir da posição dada. Leia os dois comprimentos e a posição, depois uma linha por texto.",
        "A partir de idade e salário de cada pessoa, calcule o percentual por faixa de salários mínimos. A amostra substitui a leitura de arquivo pela entrada do programa.",
    ],
    "2008.2.2": [
        "Preencha o vetor com reais no intervalo dado. Ao sortear uma célula ocupada, busque a vaga seguinte circularmente.",
        "Conte as ocorrências da palavra na frase e imprima as posições iniciais. Leia os dois comprimentos, a frase e a palavra.",
    ],
    "2012.2.2": [
        "Leia dois conjuntos de inteiros positivos, cada um terminado por zero. Imprima Sim se forem disjuntos e Nao se compartilharem algum elemento.",
        "Conte as repetições de trechos consecutivos de mesmo valor, distinguindo comprimentos diferentes. Imprima a base do trecho mais frequente.",
    ],
    "2012.1.2": [
        "Calcule a média dos algarismos do inteiro lido. Imprima com duas casas decimais.",
        "Implemente a função que retorna o menor primo estritamente maior que o inteiro dado.",
        "Leia sextetos de coordenadas até seis zeros. Para cada triângulo, calcule os três comprimentos euclidianos.",
        "Determine o resultado do programa misterioso da prova e acompanhe as alterações de n1 e n2 pela pilha.",
    ],
    "2004.2.2": [
        "Verifique se dois vetores de reais têm os mesmos elementos com as mesmas multiplicidades, sem ordenar.",
        "Leia duas matrizes. Se a transposta de A for igual a B, imprima a transposta de B.",
        "Explique a passagem de parâmetros por valor e por referência e mostre os efeitos em um exemplo.",
    ],
    "2011.1.3": [
        "Aplique deslocamentos circulares horizontais e verticais a uma matriz. Os pares zero encerram os comandos e depois os casos de teste.",
        "Conte todas as ocorrências do padrão em todos os quadros de cada vídeo, inclusive ocorrências sobrepostas.",
    ],
    "2007.1.3": [
        "Leia uma matriz e crie um vetor de registros que guarda somente as entradas diferentes de zero, com suas coordenadas.",
        "Leia a representação esparsa e expanda-a para uma matriz que contenha também os zeros.",
        "Leia um vetor por linha, começando pelo seu tamanho. Mostre o vetor original e a compactação sem elementos repetidos. Tamanho zero encerra.",
    ],
    "2005.1.2": [
        "Escreva uma função que informa se o vetor está em ordem crescente.",
        "Verifique a ordem de dois vetores, ordene-os quando necessário e imprima a intercalação crescente.",
        "Calcule o mínimo múltiplo comum de 34 inteiros armazenados num vetor.",
        "Leia dez letras de A a Z e imprima cada letra repetida uma única vez.",
        "Use busca binária num vetor ordenado para encontrar o menor índice que contém o valor.",
    ],
    "2004.1.2": [
        "Leia o número de coeficientes e os coeficientes em ordem crescente de expoente. Escreva o polinômio derivado.",
        "Some dois números representados por vetores de dígitos decimais, propagando o vai-um.",
        "Use busca binária num vetor ordenado e informe a posição do número, ou zero se estiver ausente.",
        "Ordene cronologicamente as datas de uma matriz, com as colunas dia, mês e ano.",
    ],
    "2011.2.2": [
        "Dadas duas coleções ordenadas de identificadores de cartas, calcule a maior troca que deixa ambos os lados sem cartas repetidas.",
        "Simule formigas no graveto da esquerda para a direita. Cada formiga move uma vez por período, inverte a direção quando a casa à frente está ocupada e cai ao sair do graveto.",
    ],
    "2003.2.2": [
        "Explique e exemplifique a passagem de parâmetros por valor e por referência.",
        "Explique por que Pascal é fortemente tipada. Mostre exemplos de atribuições compatíveis e indique as incompatíveis.",
        "Some duas horas, com o transporte de minutos para horas.",
        "Compare duas datas e retorne verdadeiro somente se a primeira for anterior à segunda.",
        "Leia nomes e datas de nascimento e ordene por idade crescente, usando inserção e a função de comparação de datas.",
    ],
    "2003.1.2": [
        "Encontre um segmento contíguo de soma máxima. O programa informa índice inicial, índice final e soma.",
        "Ordene dois vetores e imprima a intercalação sem armazená-la em um terceiro vetor.",
        "Calcule o produto de uma matriz real por um vetor real de dimensão compatível.",
        "Simule os totais dos 20 regimentos ao longo das semanas e descubra em qual semana o quinto é enviado.",
    ],
    "2002.2.3": [
        "Compare duas palavras de até vinte caracteres e retorne -1, 0 ou 1, conforme a ordem lexicográfica.",
        "Some diretamente os oito vizinhos de uma célula interior, sem usar controle de fluxo no cálculo.",
        "Explique o acesso inválido na borda e mostre como uma margem de zeros permite usar a mesma soma.",
        "Implemente multiplicação pelos passos de dobrar e dividir por dois, sem vetor.",
        "Insira cada real na posição correta em uma lista encadeada em ordem crescente.",
    ],
    "2002.2.2": [
        "Procure dois segmentos contíguos e consecutivos iguais em um vetor de reais. Imprima a posição inicial e o comprimento.",
        "Gere dez linhas do triângulo de Pascal alternando dois vetores.",
        "Aproxime uma raiz do polinômio pelo método de Newton. Leia coeficientes, aproximação inicial, tolerância e limite de iterações.",
    ],
    "1995.1.2": [
        "Versão em Pascal. Simule os totais dos 20 regimentos e descubra em qual semana o quinto é enviado.",
        "Contabilize as trocas da ordenação por seleção para cada uma das cinco sequências.",
        "Versão em Pascal. Inicialize o vetor de 50 posições, começando no índice zero. Use 7 nos índices pares e -2 nos ímpares, com um laço e sem testes condicionais.",
        "Discuta quais dos problemas exigem guardar os valores num vetor. O programa demonstra a ordenação.",
    ],
    "1995.1.3": [
        "Versão em Pascal. Defina uma localização com latitude e longitude, cada uma composta de graus, minutos, segundos e direção.",
        "Versão em Pascal. Compare duas palavras lexicograficamente. O tipo String em Pascal armazena o comprimento sem usar o terminador de C.",
        "Versão em Pascal. Siga a tabela do enunciado para multiplicar, dividindo o primeiro fator inteiro por dois e dobrando o segundo.",
        "Versão em Pascal. Some duas horas e converta o excedente de minutos.",
    ],
}
for path in sorted(exam_dir.glob("*.pdf"), reverse=True):
    if not re.fullmatch(r"\d{4}\.\d\.\d", path.stem):
        continue
    year, term, number = path.stem.split(".")
    id_ = "prova-" + path.stem.replace(".", "-")
    shutil.copyfile(path, archive / path.name)
    raw = extract(path)
    pages = [page.strip("\n") for page in raw.split("\f") if page.strip()]
    text = "\n\n".join(pages)
    if not text:
        text = "Abra o PDF para ler a prova digitalizada."
    reference = f"Prova {path.stem} · UFPR, Algoritmos e Estruturas de Dados I."
    title = f"{year}.{term} · Prova {number}"
    url = "conteudo/provas/" + path.name
    exam = make_entry(id_, "prova", title, text, reference, url, exam_samples.get(path.stem))
    questions = exam_questions.get(path.stem, [])
    if path.stem == "1995.1.2":
        exam["aviso"] = "As quatro primeiras questões têm solução. O PDF original termina no meio da questão 5."
    if questions:
        exam["questoes"] = [f"{id_}-q{i}" for i in range(1, len(questions) + 1)]
    register(exam)
    if path.stem != "2025.1.2":
        for number, statement in enumerate(questions, 1):
            register(make_entry(f"{id_}-q{number}", "prova", f"{title} · Questão {number}",
                statement, reference, url))

exam_2025_url = "conteudo/provas/2025.1.2.pdf"
if (archive / "2025.1.2.pdf").exists():
    register(make_entry("prova-2025-1-2-q1", "prova", "2025.1 · Prova 2 · Questão 1",
        "Leia um vetor de inteiros não negativos terminado por zero e depois um valor alvo. "
        "Procure uma subsequência contígua com soma igual ao alvo. Imprima os índices de início e fim, começando em 1. "
        "Se houver mais de uma opção, escolha o menor índice inicial. Se não houver nenhuma, imprima NAO. "
        "Confira a formulação e os outros exemplos no PDF original.",
        "UFPR · Segunda Prova de Algoritmos e Estruturas de Dados I · 28/05/2025, questão 1.",
        exam_2025_url, sample("1 2 3 7 5 0\n12\n", "2 4\n")))
    register(make_entry("prova-2025-1-2-q2", "prova", "2025.1 · Prova 2 · Questão 2",
        "Escreva uma função que receba um vetor com n − 1 inteiros distintos, entre 1 e n. "
        "O vetor tem valores em ordem arbitrária e falta exatamente um inteiro do intervalo. "
        "Devolva esse inteiro. O programa chamador abaixo testa o primeiro exemplo do PDF.",
        "UFPR · Segunda Prova de Algoritmos e Estruturas de Dados I · 28/05/2025, questão 2.",
        exam_2025_url, sample("", "4\n")))

for id_ in ("leituras-acima-do-limite", "fileiras-de-sensores"):
    data = json.loads((content / (id_ + ".json")).read_text())
    data.pop("fonteInicial", None)
    data.pop("fonteC", None)
    register(data)
write_json(content / index_name, {"atividades": entries})
print({mode: sum(entry["modo"] == mode for entry in entries) for mode in ("exercicios", "prova")})
