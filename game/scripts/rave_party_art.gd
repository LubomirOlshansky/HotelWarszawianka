class_name RavePartyArt
extends Resource
## The meshes of the rave under the bridge as they are stored (tools/bake_rave_party.gd makes them out of the reel's
## rig, rave_show.gd, which itself never goes into an app): rave_scene.gd and speakers.gd draw them.

## A figure's pictures, by "WHO_MOVE": one mesh for each step of the four beats, first to last.
@export var figures := {}
## Everything that stands still or moves whole: "stage", "cloth", "ground", "bridge", "water", "city", "boat",
## "stack" (Mati's loudspeakers), "tram", "leek" and so on.
@export var things := {}
## The words sprayed on the cloth over the stage.
@export var cloth: Texture2D

## The officers' take ("COP0", "COP1"): PER_BEAT pictures a beat from COP_FROM beats after the music stops; the bass is
## back after SILENCE_BEATS. The last COP_LOOP pictures go round.
const PER_BEAT := 6.5
const SILENCE_BEATS := 12.0
const COP_FROM := 3.5
const COP_LOOP := 13
const COP_PICTURES := 95
