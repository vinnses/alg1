#!/usr/bin/env python3
"""Compile each available solution and check its study cases with Free Pascal."""
import argparse
from concurrent.futures import ThreadPoolExecutor
import json
from pathlib import Path
import subprocess
import tempfile


def read_json(path):
    return json.loads(path.read_text(encoding="utf-8"))


def verify(catalog_item, content, extra_cases, compiler, flags):
    identifier = catalog_item["id"]
    source = (content / catalog_item["solucao"]).resolve()
    primary = read_json(content / f"{identifier}.json")["caso"]
    cases = extra_cases.get(source.stem, [primary])
    with tempfile.TemporaryDirectory(prefix="alg1-fpc-") as temporary:
        binary = Path(temporary) / source.stem
        compilation = subprocess.run(
            [compiler, *flags, "-v0", "-Mobjfpc", "-Cr", "-Co",
             f"-o{binary}", f"-FU{temporary}", str(source)],
            capture_output=True, text=True, timeout=20, check=False,
        )
        if compilation.returncode != 0:
            raise ValueError(f"{identifier}\n{compilation.stdout}{compilation.stderr}")
        for number, case in enumerate(cases, 1):
            result = subprocess.run(
                [str(binary)], input=case["entrada"], capture_output=True,
                text=True, timeout=5, check=False,
            )
            if result.returncode != 0 or result.stdout.split() != case["saida"].split():
                raise ValueError(
                    f"{identifier}, caso {number}\n"
                    f"Esperada: {case['saida']!r}\n"
                    f"Obtida:   {result.stdout!r}\n{result.stderr}"
                )
    return len(cases)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--content", type=Path, default=Path("content"))
    parser.add_argument("--compiler", default="fpc")
    parser.add_argument("--flag", action="append", default=[])
    args = parser.parse_args()
    cases = read_json(Path(__file__).with_name("casos-adicionais.json"))
    catalog = read_json(args.content / "catalogo.json")["atividades"]
    solutions = [item for item in catalog if item["solucao"]]
    with ThreadPoolExecutor(max_workers=6) as pool:
        jobs = [
            pool.submit(verify, item, args.content, cases, args.compiler, args.flag)
            for item in solutions
        ]
        count = sum(job.result() for job in jobs)
    print(f"{len(solutions)} soluções e {count} casos verificados no Free Pascal.")


if __name__ == "__main__":
    main()
