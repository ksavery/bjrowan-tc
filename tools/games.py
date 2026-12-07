"""The game this repo stages (tools/stage.py)."""
DATA_PK3 = "Totengraeber-data.pk3"
GAMES = [
    dict(title="Project Totengraeber", ext="BJ3", source_ext="BJ3", gamemaps_md5="3f552e9d", palette="Wolf3D.pal",
         download="toten-p2final.zip (Wolf3D.net / DieHard Wolfers)", digisounds=True, adlibsfx=True,
         extras=[("*HELPART.BJ3", "Data/BJ3", "")]),  # the Read This! article (F1)
]
