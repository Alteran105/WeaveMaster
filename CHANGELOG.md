# Changelog

## 2.0.0-alpha7

- Přidána skutečná adaptivní kalibrace pohybu.
- Addon měří efektivní čas od doporučení MOVE IN do stabilního melee dosahu.
- Addon měří čas od potvrzeného Raptor Striku do stabilního opuštění melee dosahu.
- Po minimálně třech platných vzorcích používá naučené hodnoty v Decision Enginu.
- Vzorky mimo rozsah 0,15–2,00 s se zahazují.
- Po osmi vzorcích se používá vyhlazený klouzavý průměr, aby jeden chybný pokus nerozhodil časování.
- HUD ukazuje stav LEARNING/ACTIVE, naučené časy a počty vzorků.
- Přidány příkazy `/weave calibrate on|off|reset|status`.
- Zachováno ruční nastavení `intime` a `outtime` jako výchozí hodnoty a fallback.
