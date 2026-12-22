let
    Fonte = MySQL.Database("localhost", "controles_grc", [ReturnSingleDatabase = true]),
    Dados = Fonte{[Schema = "controles_grc", Item = "vw_controles_powerbi"]}[Data],
    Tipos = Table.TransformColumnTypes(Dados, {{"data_abertura", type date}, {"prazo", type date}, {"data_conclusao", type date}, {"horas_estimadas", Int64.Type}, {"risco_ordem", Int64.Type}, {"status_ordem", Int64.Type}})
in
    Tipos
