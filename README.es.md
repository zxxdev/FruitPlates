[English](README.md) · **Español**

# FruitPlates

> **Este es un fork no oficial, para World of Warcraft 3.3.5a (Wrath of the Lich King, build 12340).** FruitPlates es obra de [Fruitdealer1337](https://github.com/Fruitdealer1337/FruitPlates), y el addon es suyo. Este fork es FruitPlates 1.0.1 con algunos cambios. Los problemas de este fork se comunican [aquí](https://github.com/zxxdev/FruitPlates/issues), no al autor original.
>
> Qué cambia (todo está en [CHANGELOG.md](CHANGELOG.md), en inglés):
>
> - Menos trabajo en cada fotograma cuando hay muchas placas en pantalla.
> - Escudo de tierra (todos los rangos) y Escudo sacro se muestran como beneficios prioritarios.
> - La placa que está bajo el cursor se resalta, con uno de cuatro estilos (General).
> - El borde de la placa se puede colorear por tipo de placa, en todos los estilos: el dorado de los estilos Rounded o la línea negra del estilo Classic (Border Color, en Nameplate Style).
>
> Descarga este fork desde sus [releases](https://github.com/zxxdev/FruitPlates/releases/latest): el enlace «Descargar FruitPlates» de más abajo es el del original. El repositorio original no tiene licencia. Este fork reconoce a su autor, y retirará sus descargas si el autor lo pide.

**Addon independiente de placas de nombre para World of Warcraft 3.3.5a / WotLK.**

Pensado sobre todo para arenas y JcJ, con especial atención a una imagen limpia, información fiable, personalización y poco consumo.

No necesita awesomeWotLK ni ninguna otra dependencia.

[Descargar FruitPlates](https://github.com/Fruitdealer1337/FruitPlates/releases/latest)

<img src="gif-media/arenashowcase1.gif" alt="Placas de FruitPlates en una arena" width="320">   <img src="gif-media/arenshowcase2.gif" alt="Placas de FruitPlates en otra arena" width="320">

---

## Placas de nombre

Personaliza por separado los jugadores enemigos, los jugadores aliados, los PNJ y las mascotas.

Elige entre los estilos Classic, Rounded y Rounded with Shadow, además de varias texturas para la barra de vida, iconos de clase, formatos del texto de vida y resaltados del objetivo.

<img src="gif-media/rounded.png" alt="FruitPlates, estilo Rounded" width="300">   <img src="gif-media/classic.png" alt="FruitPlates, estilo Classic" width="300">

## Beneficios y perjuicios

FruitPlates trae más de 300 ID de hechizos ya configurados y un gestor de auras (Aura Manager) totalmente personalizable dentro del juego.

- Cuatro grupos de auras enemigas independientes
- Un gestor de auras aparte para los aliados
- Búsqueda de hechizos por nombre o ID, incluidos sus distintos rangos
- Prioridades, contornos y brillos personalizados
- Listas negras y ajustes de distribución independientes

Ya no hace falta editar ficheros Lua. Basta con hacer clic en un grupo de auras en la vista previa de la configuración para personalizarlo.

<img src="gif-media/aura_managed.png" alt="Gestor de auras de FruitPlates" width="750">

## Barras de lanzamiento

Sigue las barras de lanzamiento de los enemigos en arena sin tenerlos como objetivo, incluidos los lanzamientos interrumpidos, los cancelados y los hechizos que no se pueden interrumpir.


<table>
  <tr>
    <td align="center"><strong>Interrumpido</strong></td>
    <td align="center"><strong>No cortar</strong></td>
    <td align="center"><strong>Cancelado</strong></td>
  </tr>
  <tr>
    <td><img src="gif-media/interrupt.gif" alt="Barra de lanzamiento interrumpida" width="200"></td>
    <td><img src="gif-media/donotkick.gif" alt="Barra de lanzamiento que no conviene cortar" width="200"></td>
    <td><img src="gif-media/canceled.gif" alt="Barra de lanzamiento cancelada" width="200"></td>
  </tr>
</table>


## Tótems

Muestra los tótems que elijas como iconos personalizables o como placas de nombre tradicionales.

En arena, los tótems compatibles pueden mostrar además una previsión de sus pulsos con barridos animados, cuentas atrás con decimales y efectos de pulso.

Así sabes cuándo se espera el próximo pulso de Tótem de tremor, Tótem de limpieza o Tótem Nexo Terrestre.

<img src="gif-media/totem_animation.gif" alt="Tótems en FruitPlates" width="150">

## Absorción

FruitPlates lleva al cliente 3.3.5a una capa de absorción al estilo moderno.

Como WotLK no da a conocer la absorción exacta que queda, FruitPlates la estima a partir de los coeficientes de los hechizos, las modificaciones de talentos y glifos, y los datos de poder con hechizos recogidos en la clasificación de arena de la temporada 8 de Warmane.

La investigación inicial abarcó 166 personajes, con 120 perfiles.

Después, los escudos aplicados, el daño absorbido y los efectos superpuestos se siguen a través del registro de combate para estimar en tiempo real la absorción que queda.

Los valores son estimaciones, no las cantidades exactas del servidor. No hace falta consultar la Armería en directo ni ninguna dependencia externa.

<img src="gif-media/absorption.gif" alt="Absorción en FruitPlates" width="300">

## Configuración

Todas las funciones visuales importantes se pueden personalizar dentro del juego.

La ventana de configuración, de tamaño ajustable, incluye vistas previas de las placas en directo, grupos de auras interactivos y vistas previas animadas de los tótems, para que veas los cambios sin entrar en combate.

La configuración se abre con `/fp`.

<img src="gif-media/gui.gif" alt="Ventana de configuración de FruitPlates" width="750">


---

## Instalación

1. Descarga la última release.
2. Extrae FruitPlates en `Interface/AddOns/`.
3. Reinicia el juego o recarga la interfaz.
4. Escribe `/fp` para abrir la configuración.

**¿Vas a actualizar?** Sustituye la carpeta antigua del addon y conserva tus SavedVariables.

## Compatibilidad

Diseñado para WoW 3.3.5a, principalmente para Warmane.

FruitPlates también funciona en campos de batalla, duelos y mundo abierto, aunque algunas funciones de seguimiento son exclusivas de arena por las limitaciones del cliente original.

Cuando no se puede identificar una unidad con seguridad, FruitPlates prefiere que falte información a que sea incorrecta.

## Agradecimientos

A **Asuri**, por su enorme apoyo durante todo el proyecto, al aportar texturas, iconos de clase, ideas, pruebas y la inspiración de varias funciones.

Y a todas las personas que han probado FruitPlates durante la beta.
