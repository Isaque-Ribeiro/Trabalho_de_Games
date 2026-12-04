# ui/screen_overlays
`ScreenOverlays` (CanvasLayer, layer 4, abaixo do HUD): `StormTint` (avermelhado), `SandStreaks` (rajadas de areia), `ColdTint` (azulado: frio e aviso de agachar) e `WhiteFade` (branco do fim).
A artista pode trocar os ColorRect por imagens com transparência. Métodos: `set_storm(on)`, `set_cold(0..1)`, `fade_to_white(segundos)`.

Tempestade em camadas, sem imagens: `StormTint` (cor) + `StormFX` (névoa densa embaixo + vinheta) + `SandPuffs` (nuvens lentas) + `SandFine` (grãos) + `SandStreaks` (riscos). Rajadas: `_process` varia a velocidade/névoa em ondas.
