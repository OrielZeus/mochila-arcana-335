Mochila Arcana
==============

Addon para WoW 3.3.5a que crea una vista extra de tus bolsas.

Idioma:

- Detecta el idioma del juego con GetLocale().
- Si el cliente usa esES/esMX muestra textos en espanol.
- En otros clientes muestra textos principales en ingles.
- Los nombres reales de items, tipos y bolsas vienen del cliente, asi que respetan el idioma instalado.

Mochila Arcana ya no reemplaza funciones protegidas de Blizzard. Esto evita el bloqueo
de acciones protegidas del cliente.

Para abrirla:

- Usa /bo o /bolsaordenada.
- O ve a Atajos de teclado y asigna una tecla a Mochila Arcana.
- Si quieres usar B, asigna B a Mochila Arcana desde Atajos de teclado.
- Tambien puedes usar /bo teclas para configurar automaticamente:
  - B abre Mochila Arcana.
  - Shift+B queda usando el atajo normal de Abrir todas las bolsas.

No mueve fisicamente los objetos al reordenar la vista. Es una vista segura para ordenar,
buscar y usar items.

Comandos:

/bo
/bolsaordenada
    Abre o cierra la ventana.

/bo reset
    Reinicia la posicion de la ventana.

/bo replace on
    Aplica atajo seguro: B para Mochila Arcana.

/bo replace off
    Mantiene desactivado el reemplazo automatico.

Funciones:

- Filtro Todo.
- Filtro Morado.
- Filtro Azul.
- Filtro Verde.
- Filtro Gris.
- Filtro Comida.
- Filtro Mision.
- Filtro Materiales.
- Filtro Pociones.
- Filtro Glifos.
- Filtro Piedras.
- Toggle secundario de estado: Todos, Liga al equipar, Ligados, No ligados.
- Busqueda por nombre.
- Boton Actualizar para rescaneear bolsas y reaplicar filtros/orden.
- La busqueda revisa nombre, tipo, subtipo y ranura de equipo.
- Ejemplos de busqueda: escudo, hombros, placas, malla, cuero, tela, arma, anillo.
- Los equipos se ordenan por item level de mayor a menor dentro de la vista.
- Click derecho sin vendedor: marca o quita favorito.
- Click derecho con vendedor: vende directo si el item no esta protegido.
- Los favoritos muestran una marca dorada y no se venden desde Mochila Arcana.
- Consumibles, piedra de hogar y objetos con Uso: se usan/abren con click derecho en vez de marcar favorito.
- Contador de espacio de bolsas: usados, total y libres.
- Detalle por bolsa, por ejemplo Mochila: 4/16 libres.
- Muestra oro, plata, cobre y honor en la parte inferior.
- En Materiales, ordena primero pociones, glifos y luego materiales por tipo.
- Actualizacion automatica cuando cambian las bolsas.
- Click izquierdo en un item: tomar/mover con el cursor.
- Drag desde un item: tomar/mover con el cursor.
- Click derecho sin vendedor: usar/abrir si el objeto tiene accion; si no, marcar o quitar favorito.
- Click derecho con un vendedor abierto: vender.
- La opcion visual de borrar esta oculta para mantener la mochila limpia.
- Con vendedor abierto, los objetos sin precio de venta se ven plomos y con X.
- Con vendedor abierto, la parte inferior muestra cuantos objetos visibles son vendibles.
- Shift/Ctrl/Alt + click: funciones modificadas normales de WoW, como linkear o probar equipo.

Notas:

- La organizacion es visual. Tus bolsas reales no se alteran al pulsar Actualizar.
- Si quieres que en otra version el addon mueva fisicamente los items,
  conviene hacerlo como opcion separada y con confirmacion para evitar errores.
