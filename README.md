# CampXP

**Your buffs, always up — from level 1 to raid night.**

CampXP watches the buffs that matter in WoW Forever and tells you when one is missing, about to run out, or when you're running low on the item that gives it. While leveling it tracks your **XP buffs** and shows exactly how much experience you lose without them. At level 60 it switches to **End Game mode** and keeps your **consumables** in check before every dungeon and raid.

---

## Leveling mode

Three icons for the three WoW Forever XP buffs:

- **Camp Benefits** — click the icon to open a grid with your Campfire Kits (Expert → Journeyman → Basic) and every camp feature you carry, sorted by profession. Click one to place it.
- **Well-Rested** (Cozy Sleeping Bag) — click to use it. The icon shows your stacks (1/3, 2/3, 3/3) and tells you when you can get up.
- **XP food** — click to open a grid with the food in your bags. XP foods are marked and sorted first, and CampXP asks before you eat one that gives no XP (optional).

**Accurate detection:** not every *Well Fed* gives XP. CampXP reads the buff and item tooltips, so only real XP food counts.

**XP lost tracking:**
- Extra lines in the default XP bar tooltip: XP gained thanks to each buff and XP lost without it, this level.
- A small red **-N** above the icon of the buff you're missing.
- A summary in chat when you level up.
- Correct math: food only boosts kill XP, Well-Rested boosts all XP (+1% per stack), bonuses add up and rested XP is excluded.

## End Game mode (beta)

When you reach level 60, CampXP offers to switch (or use `/cxp mode` anytime):

- The Sleeping Bag and XP tracking are hidden.
- The food icon shows the stat of your **Well Fed** ("+6 Sta/Spi"), and the food grid marks each food with its stat — in the colors you choose.
- A new **Consumables** icon tracks the elixirs, flasks, scrolls and weapon stones/oils in your bags, **automatically**:
  - Shows how many are up ("3/4") and the time of the one that expires first.
  - **Reminders when you enter a dungeon/raid and on ready check**: what's missing, what's about to expire, and what's running low.
  - Knows the **WoW Forever stacking rules**: buffs that don't stack count as one (Scroll of Strength, Elixir of Greater Strength and Juju Power: the stronger one wins), and combined elixirs cover the simple ones they replace (with Elixir of the Phalanx up, it won't ask for health or armor elixirs).
  - **Class buffs cover their scroll**: if a mage gives you Arcane Intellect, CampXP won't ask you to use your Scroll of Intellect.
  - **Weapon stones, oils and poisons**, even with Windfury on the same weapon. When dual wielding, clicking one shows your two weapons (main hand left, off-hand right) with their current enchant, so you choose where it goes.
  - The green check in the grid means that buff is already up.
  - Learns exactly which buff each item gives the moment you use it. Right-click any item to stop tracking it, link it to a buff by hand, choose its alerts or **report a problem**.

### Presets by spec

Right-click the Consumables icon and pick your spec (all classes) and a level: **Casual** (food), **Gamer** (+ the main elixirs) or **Hardcore** (+ flask and the expensive extras). Lists are based on WoW Forever class guides.

- The grids show everything your spec can use: the recommended items, their **alternatives** (another food, another flask, a cheaper elixir) and optional extras. What you don't have appears in grey.
- **Any alternative fulfills the slot**: bring the one that fits the encounter or your budget. Optional extras never count as missing.
- When you enter a dungeon/raid or get a ready check, CampXP tells you what you still need to buy.
- Click a grey item with the Auction House open to search for it (uses Auctionator if installed).

*End Game mode is in beta: consumable detection is still being tuned. Reports are very welcome.*

## Settings (`/cxp`)

- **General** — mode switch, a live table of your tracked buffs (status, time, items in bags, bonus) and behavior options.
- **Tooltip** — for each icon, choose which lines show **always, only while holding Shift, or never**, with a live preview.
- **Design** — icon style (Round, Minimal, Classic), size, spacing, horizontal/vertical layout, text sizes, what text to show, grid position/columns/button size, and stat colors in the grid. Live preview included.
- Optional: hide the icons in combat, and hide regular food and water (no stats or XP) from the food grid.
- **Notifications** — big on-screen text (position and size), chat message, icon flash, sounds for each type of alert (with a play button), reminder timing, a per-buff alert table, "don't alert when…" (combat, city, mounted, dead, flying, AFK, in a dungeon) and test buttons.
- **Party reminder (Leveling)** — in dungeons, CampXP posts a short XP food reminder in party chat when you enter and when your own XP food is about to end (out of combat, at most every 10 min). Optional outside dungeons (off by default). Choose when to remind — buff about to end, no buff, or both — and the time for each, or edit the message, in Notifications.
- **Changelog** — what's new, right in the game.

## Commands

| Command | Description |
|---|---|
| `/cxp` | Open settings |
| `/cxp mode` | Switch between Leveling and End Game |
| `/cxp style` | Switch icon style (Round → Minimal → Classic) |
| `/cxp xp` | XP gained/lost this session and level |
| `/cxp status` | Current state of your buffs |
| `/cxp food` | How your current Well Fed was classified |
| `/cxp cons` | Consumables in your bags and how they are detected |
| `/cxp test` | Test the alerts |
| `/cxp lock` | Lock/unlock frames |
| `/cxp reset` | Reset frame positions |

Move the icons with **Shift + drag**. A **minimap button** gives you a quick status and opens the settings.

## Notes

- During combat the game hides aura data from addons; CampXP keeps showing the last known state and refreshes when combat ends.
- Grid buttons can't be used in combat (Blizzard restriction).
- English and Spanish (esES/esMX).

---

# CampXP (Español)

**Tus buffs siempre activos, del nivel 1 a la noche de raid.**

CampXP vigila los buffs que importan en WoW Forever y te avisa cuando falta uno, cuando está por acabarse o cuando te queda poco del ítem que lo da. Mientras subes de nivel controla tus **buffs de XP** y te muestra cuánta experiencia pierdes sin ellos. Al nivel 60 pasa al **modo End Game** y cuida tus **consumibles** antes de cada dungeon y raid.

## Modo Leveling

- **Camp Benefits:** clic en el ícono para elegir kit de fogata u objeto de campamento en una grilla.
- **Well-Rested** (saco de dormir): clic para usarlo; muestra los stacks (1/3, 2/3, 3/3) y avisa cuando ya puedes levantarte.
- **Comida con XP:** clic para elegir en una grilla; las de XP van primero y marcadas, y pregunta antes de comer una sin XP (opcional).
- Detección real de comida con XP leyendo los tooltips.
- **XP perdida:** en el tooltip de la barra de XP, sobre el ícono (**-N**) y en el chat al subir de nivel, con el cálculo correcto de cada bonus.

## Modo End Game (beta)

- Se ofrece al llegar al nivel 60 (o con `/cxp mode`). Oculta el saco y la XP.
- La comida muestra la estadística de tu **Bien alimentado** y la grilla la marca con el color que elijas.
- Ícono de **Consumibles** que vigila **automáticamente** elixires, frascos, pergaminos y piedras/aceites de tus bolsas:
  - Avisos **al entrar a dungeon/raid y en el ready check**: qué falta, qué está por expirar y qué te queda poco.
  - Conoce las **reglas de acumulación de WoW Forever**: los buffs que no se acumulan cuentan como uno (gana el mayor), los elixires combinados cubren a los simples que reemplazan (con Elixir of the Phalanx no te pide los de salud ni armadura) y los **buffs de clase cubren su pergamino** (con Arcane Intellect no te pide el pergamino de Intelecto).
  - **Piedras, aceites y venenos** de arma, incluso con Windfury. Con dos armas, al hacer clic eliges en cuál aplicarlo (principal a la izquierda, secundaria a la derecha).
  - Check verde en la grilla = ese buff ya está puesto. Clic derecho para dejar de vigilar, vincular a mano, elegir avisos o **reportar un problema**.

### Predeterminados por spec

Clic derecho en el ícono de Consumibles y eliges tu spec (todas las clases) y un nivel: **Casual** (comida), **Gamer** (+ los elixires principales) o **Hardcore** (+ frasco y los extras más caros). Las listas se basan en guías por clase de WoW Forever.

- Las grillas muestran todo lo que tu spec puede usar: lo recomendado, sus **alternativas** (otra comida, otro frasco, un elixir más barato) y los opcionales. Lo que no tienes sale en gris.
- **Cualquier alternativa cumple**: lleva la que convenga según el encuentro o tu presupuesto. Los opcionales nunca cuentan como faltantes.
- Al entrar a un dungeon/raid o en el ready check, CampXP te dice qué te falta comprar.
- Clic en un ítem gris con la casa de subastas abierta para buscarlo (usa Auctionator si lo tienes).

*El modo End Game está en beta: la detección de consumibles aún se está ajustando. Los reportes son bienvenidos.*

## Configuración (`/cxp`)

- **General:** modo, tabla en vivo de tus buffs y comportamiento.
- **Tooltip:** por cada ícono, qué líneas se ven siempre, solo con Shift o nunca, con vista previa.
- **Diseño:** estilo, tamaño, espacio, orientación, textos, grilla y colores de estadísticas, con vista previa.
- Opcional: ocultar los íconos en combate y ocultar de la grilla la comida y el agua normales (sin estadísticas ni XP).
- **Notificaciones:** texto grande (posición y tamaño), chat, destello, sonidos por tipo de aviso, tiempos, tabla de avisos por buff, "no avisar cuando…" y botones de prueba.
- **Recordatorio al grupo (Leveling):** en mazmorras, CampXP escribe en party un recordatorio de comida XP al entrar y cuando se te está por acabar la tuya (fuera de combate, como máximo cada 10 min). También puede avisar fuera de mazmorras (viene apagado). En Notificaciones eliges cuándo avisar (buff por acabarse, sin buff o ambos), el tiempo de cada uno y el texto.
- **Novedades:** el changelog dentro del juego.

Comandos: `/cxp`, `/cxp mode`, `/cxp style`, `/cxp xp`, `/cxp status`, `/cxp food`, `/cxp cons`, `/cxp test`, `/cxp lock`, `/cxp reset`. Mueve los íconos con **Shift + arrastrar**.
