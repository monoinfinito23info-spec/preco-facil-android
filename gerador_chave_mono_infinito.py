import hashlib
import sys

SEGREDO = "MONO_INFINITO_PRECO_FACIL_AO_2026"

def gerar_chave(install_id: str) -> str:
    norm = install_id.strip().upper()
    digest = hashlib.sha256(f"{norm}|{SEGREDO}".encode("utf-8")).hexdigest().upper()
    return f"MI-{digest[0:4]}-{digest[4:8]}-{digest[8:12]}"

if __name__ == "__main__":
    if len(sys.argv) > 1:
        codigo = sys.argv[1]
    else:
        codigo = input("Digite o ID-INSTALACAO do cliente (ex: PF-8K4M-29X1): ")
    print("Chave de ativacao:", gerar_chave(codigo))
