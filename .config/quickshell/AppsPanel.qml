// Buscador: aplicaciones, ventanas, acciones y cuentas
ListPanel {
    hint: "Buscar o calcular"
    empty: "No encontré nada con ese nombre"
    find: text => Apps.search(text)
    onChosen: row => row.run()
}
