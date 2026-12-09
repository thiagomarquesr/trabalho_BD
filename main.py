from datetime import date

import psycopg

from conexao import conectar


def ler_data(mensagem):
    return date.fromisoformat(input(mensagem))


def consultar_agenda():
    id_sala = int(input("ID da sala: "))
    dia = ler_data("Data (AAAA-MM-DD): ")

    with conectar() as conexao:
        with conexao.cursor() as cursor:
            cursor.execute(
                """
                SELECT id_reserva, nome_usuario, inicio, fim, quantidade_pessoas
                FROM public.v_agenda_dia
                WHERE id_sala = %s AND inicio::date = %s
                ORDER BY inicio
                """,
                (id_sala, dia),
            )
            reservas = cursor.fetchall()

    if not reservas:
        print("Nenhuma reserva ativa encontrada.")
        return

    for reserva in reservas:
        print(reserva)


def criar_reserva():
    id_usuario = int(input("ID do usuário: "))
    id_sala = int(input("ID da sala: "))
    inicio = input("Início (AAAA-MM-DD HH:MM:SS-03): ")
    fim = input("Fim (AAAA-MM-DD HH:MM:SS-03): ")
    quantidade = int(input("Quantidade de pessoas: "))

    with conectar() as conexao:
        with conexao.cursor() as cursor:
            cursor.execute(
                """
                SELECT public.criar_reserva(
                    %s::INTEGER,
                    %s::INTEGER,
                    %s::TIMESTAMPTZ,
                    %s::TIMESTAMPTZ,
                    %s::INTEGER
                )
                """,
                (id_usuario, id_sala, inicio, fim, quantidade),
            )
            id_reserva = cursor.fetchone()[0]
        conexao.commit()

    print(f"Reserva criada: {id_reserva}")


def cancelar_reserva():
    id_reserva = int(input("ID da reserva: "))

    with conectar() as conexao:
        with conexao.cursor() as cursor:
            cursor.execute(
                "SELECT public.cancelar_reserva(%s::INTEGER)",
                (id_reserva,),
            )
        conexao.commit()

    print("Reserva cancelada.")


def consultar_ocupacao():
    id_sala = int(input("ID da sala: "))
    mes = ler_data("Mês de referência (AAAA-MM-01): ")

    with conectar() as conexao:
        with conexao.cursor() as cursor:
            cursor.execute(
                """
                SELECT mes, segundos_ocupados, segundos_disponiveis,
                       taxa_percentual
                FROM public.mv_ocupacao_mensal
                WHERE id_sala = %s AND mes = %s
                """,
                (id_sala, mes),
            )
            resultado = cursor.fetchone()

    if resultado is None:
        print("Não há relatório materializado para essa sala e mês.")
        return

    print(resultado)


def executar_opcao(opcao):
    operacoes = {
        "1": consultar_agenda,
        "2": criar_reserva,
        "3": cancelar_reserva,
        "4": consultar_ocupacao,
    }
    operacoes[opcao]()


def main():
    while True:
        print("\nSISTEMA DE RESERVA DE SALAS E LABORATÓRIOS")
        print("1 - Consultar agenda")
        print("2 - Criar reserva")
        print("3 - Cancelar reserva")
        print("4 - Consultar ocupação mensal")
        print("0 - Sair")

        opcao = input("Escolha uma opção: ")
        if opcao == "0":
            break

        try:
            executar_opcao(opcao)
        except (ValueError, psycopg.Error) as erro:
            print(f"Operação não realizada: {erro}")


if __name__ == "__main__":
    main()
