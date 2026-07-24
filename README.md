# WeaveMaster 2.0.0-alpha7

Testovací addon pro Survival Hunter melee weaving v TBC Classic.

## Instalace

1. Smaž starou složku `Interface/AddOns/WeaveMaster`.
2. Rozbal složku `WeaveMaster` z archivu do `Interface/AddOns`.
3. Ve hře použij `/reload`.
4. Na HUDu ověř text `WEAVEMASTER 2.0 ALPHA 7`.

## Doporučený test

```text
/weave scale 2
/weave details
/weave debug
/weave calibrate reset
/weave calibrate on
```

První tři platné weavy se HUD učí a ukazuje `Cal LEARNING`. Potom přejde na `Cal ACTIVE` a Decision Engine začne používat naměřené časy.

## Kalibrační příkazy

- `/weave calibrate status` – zobrazí naučené časy a počty vzorků.
- `/weave calibrate reset` – smaže všechny naučené vzorky.
- `/weave calibrate on` – zapne adaptivní časování.
- `/weave calibrate off` – použije ruční `intime` a `outtime`.

Měření MOVE IN zahrnuje reakční dobu hráče i samotný doběh. Měření MOVE OUT začíná potvrzeným zásahem nebo minutím Raptor Striku a končí stabilním opuštěním melee dosahu. Neplatné nebo přerušené pokusy se po dvou sekundách zahodí.

## Ostatní příkazy

- `/weavetest`
- `/weave status`
- `/weave lock`, `/weave unlock`, `/weave reset`
- `/weave scale 0.5` až `/weave scale 3`
- `/weave intime 0.52`, `/weave outtime 0.52`
- `/weave safety 0.10`, `/weave latency 0.06`, `/weave clip 0.45`
